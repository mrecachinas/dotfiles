# Dotfiles

## New macOS setup

Start fresh, then run:

```sh
curl -fsSL https://raw.githubusercontent.com/mrecachinas/dotfiles/main/setup.sh | bash
```

The launcher is for Apple Silicon Macs. It installs the Xcode Command Line
Tools, Homebrew, mise, and chezmoi if needed. Chezmoi applies the configuration,
then `mise bootstrap` installs the workstation packages and version-pinned tools.
A final chezmoi apply refreshes Git signing settings and installs Vim plugins.

- `[bootstrap.packages]` in the mise config owns the regular packages and casks.
  The much smaller Brewfile keeps the taps, service restart and link settings,
  plus the existing 1Password and VS Code Insiders casks.
- mise installs the pinned uv interpreters before Python-backed tools, then
  installs VS Code Insiders extensions and App Store apps after the tools.
- Chezmoi remains the only dotfile manager. Using `mise dot` for the same files
  would create competing owners. Private machine-only mise entries stay in the
  local chezmoi override, outside this repo.

To update dotfiles and rerun the full setup, rerun the launcher. To apply the
current machine configuration without pulling dotfiles, run `mise bootstrap`
from your home directory. Preview it with `mise bootstrap --dry-run`; the preview
prints the compatibility and setup steps without running them. Nothing in this
setup prunes Homebrew or uninstalls existing packages.

Sign in to the App Store before installing App Store apps. To skip only those
apps on the first run, use:

```sh
curl -fsSL https://raw.githubusercontent.com/mrecachinas/dotfiles/main/setup.sh | DOTFILES_SKIP_MAS=1 bash
```

You can also use `DOTFILES_SKIP_MAS=1 mise bootstrap` once the dotfiles are in place.
After signing in, rerun setup without the variable. Open 1Password and enable
the SSH agent for Git signing, run `gh auth login`, and run `:Copilot setup` in Vim
if needed.

## GitHub Codespaces

Select this repository as your dotfiles repository at [github.com/settings/codespaces](https://github.com/settings/codespaces); Codespaces runs the generated `install.sh` automatically. It skips Homebrew, `mas`, and macOS-only files, and leaves Git identity, signing, and credential configuration to Codespaces.

Enable GPG verification in Codespaces settings for signed commits. Put project toolchains in each repository's devcontainer.
