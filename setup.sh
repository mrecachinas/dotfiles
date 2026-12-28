#!/usr/bin/env bash
set -euo pipefail

DOTFILES_REPO="${DOTFILES_REPO:-https://github.com/mrecachinas/dotfiles.git}"
CHEZMOI_SOURCE_DIR="${CHEZMOI_SOURCE_DIR:-$HOME/.local/share/chezmoi}"

log() {
    printf '\n==> %s\n' "$*"
}

warn() {
    printf '\n!! %s\n' "$*" >&2
}

with_tty() {
    if ( : </dev/tty ) 2>/dev/null; then
        "$@" </dev/tty
    else
        "$@"
    fi
}

press_return() {
    printf '%s' "$1" >/dev/tty
    read -r _ </dev/tty
}

load_homebrew_shellenv() {
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    elif command -v brew >/dev/null 2>&1; then
        eval "$(brew shellenv)"
    fi
}

ensure_xcode_command_line_tools() {
    if xcode-select -p >/dev/null 2>&1; then
        log "Xcode Command Line Tools already installed"
        return
    fi

    log "Installing Xcode Command Line Tools"
    xcode-select --install || true

    until xcode-select -p >/dev/null 2>&1; do
        if ! ( : </dev/tty ) 2>/dev/null; then
            warn "Finish installing Xcode Command Line Tools, then rerun setup."
            exit 1
        fi
        press_return "Finish the Xcode Command Line Tools installer, then press Return to continue..."
    done
}

ensure_homebrew() {
    load_homebrew_shellenv
    if command -v brew >/dev/null 2>&1; then
        log "Homebrew already installed"
        return
    fi

    log "Installing Homebrew"
    local installer
    installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    with_tty /bin/bash -c "$installer"

    load_homebrew_shellenv
}

ensure_setup_tools() {
    if ! command -v mise >/dev/null 2>&1; then
        brew install mise
    fi
    if ! command -v chezmoi >/dev/null 2>&1; then
        brew install chezmoi
    fi
}

apply_dotfiles() {
    log "Applying dotfiles"
    if [[ -d "$CHEZMOI_SOURCE_DIR/.git" ]]; then
        with_tty chezmoi --source "$CHEZMOI_SOURCE_DIR" update --apply=false
    fi
    with_tty chezmoi --source "$CHEZMOI_SOURCE_DIR" init --apply --exclude=scripts "$DOTFILES_REPO"
}

print_next_steps() {
    cat <<'EOF'

Setup is complete.

If any account-gated steps were skipped, finish these and rerun the same command:
  - Sign in to the App Store for Mac App Store apps.
  - Open 1Password and enable the SSH agent in Settings > Developer.
  - Run `gh auth login` for GitHub CLI/git HTTPS credentials.
  - Open Vim and run `:Copilot setup`.

Rerun anytime:
  curl -fsSL https://raw.githubusercontent.com/mrecachinas/dotfiles/main/setup.sh | bash
EOF
}

main() {
    if [[ "$(uname -s)" != "Darwin" ]]; then
        warn "This setup script is only intended for macOS; Codespaces use install.sh."
        exit 1
    fi

    if [[ "$(uname -m)" != "arm64" ]]; then
        warn "Run this setup on Apple Silicon in a native arm64 shell."
        exit 1
    fi

    case "${DOTFILES_SKIP_MAS:-0}" in
        0|1) ;;
        *) warn "DOTFILES_SKIP_MAS must be 0 or 1"; exit 1 ;;
    esac

    cd "$HOME"
    log "Starting macOS setup"
    ensure_xcode_command_line_tools
    ensure_homebrew
    ensure_setup_tools
    apply_dotfiles
    log "Running mise bootstrap"
    with_tty mise bootstrap
    # Re-render signing settings and install Vim plugins after packages are available.
    with_tty chezmoi --source "$CHEZMOI_SOURCE_DIR" apply
    print_next_steps
}

main "$@"
