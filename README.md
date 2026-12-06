<h1 align="center">Welcome to Ivan's dotfiles 👋</h1>

<p align="center">
  <a href="https://github.com/IvanWng97/dotfiles/actions/workflows/lint.yml"><img src="https://github.com/IvanWng97/dotfiles/actions/workflows/lint.yml/badge.svg" alt="lint"></a>
  <a href="https://github.com/IvanWng97/dotfiles/actions/workflows/bootstrap.yml"><img src="https://github.com/IvanWng97/dotfiles/actions/workflows/bootstrap.yml/badge.svg" alt="bootstrap"></a>
  <a href="https://github.com/IvanWng97/dotfiles/actions/workflows/brewfile.yml"><img src="https://github.com/IvanWng97/dotfiles/actions/workflows/brewfile.yml/badge.svg" alt="brewfile"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
</p>

💻 ghostty, zsh, fish, tmux, starship, helix, lazygit, homebrew — my whole world
<div align="center">
<img width="720" alt="IMG_1059" src="https://user-images.githubusercontent.com/39482599/222035732-e245becc-dd67-4d42-8c8c-28a2592d4d13.png">
</div>

## Initial Setup and Installation

> All shell commands manage **globally installed packages** (Homebrew, npm, pipx, cargo, mas).

The repo lives at `~/dotfiles/` and is a [chezmoi](https://www.chezmoi.io) source directory: `.chezmoiroot` points chezmoi at [`home/`](home), and the rest of the repo (scripts, `Backup/`, CI) stays out of `$HOME`.

### Fresh Mac

```sh
xcode-select --install        # one-time, GUI prompt
git clone https://github.com/IvanWng97/dotfiles.git ~/dotfiles
cd ~/dotfiles && make bootstrap
```

`make bootstrap` installs Homebrew and chezmoi, runs `chezmoi init --apply` (which asks once for this machine's git name and email), then `make install`. Pass `SKIP_INSTALL=1` to skip the package install step.

### How the dotfiles are applied

chezmoi runs in [symlink mode](https://www.chezmoi.io/user-guide/frequently-asked-questions/design/): every plain file under `home/` becomes a symlink in `$HOME`, so editing `~/.zshrc` edits the repo. Two kinds of file are generated instead, and change in their source followed by `chezmoi apply`:

- **Templates** (`*.tmpl`) — machine-specific values from `~/.config/chezmoi/chezmoi.toml`, e.g. the git identity in [`home/dot_config/git/config.tmpl`](home/dot_config/git/config.tmpl). `~/.gitconfig` is left to tools such as `gh auth setup-git`.
- **`~/.claude/settings.json`** — Claude Code rewrites it in place, so [`modify_settings.json.tmpl`](home/dot_claude/modify_settings.json.tmpl) only merges the top-level keys the repo owns (those in `Backup/claude-settings.json`) and keeps everything else Claude Code writes.

### Workflows

| Command | What it does |
| --- | --- |
| `make bootstrap` | Fresh-machine setup: Homebrew + chezmoi + `chezmoi init --apply` + `make install`. Idempotent. |
| `chezmoi apply` | Re-apply after adding a file under `home/` or changing a template. `chezmoi diff` previews it. |
| `make install` | Installs rustup, then everything in `Backup/Brewfile` (brew bundle covers taps, formulas, casks, mas, vscode, cargo and npm), `requirements.txt`, fisher plugins from `fish_plugins`, and tpm + plugins. |
| `make doctor` | Runs every health check: zsh syntax on each script, `chezmoi verify`, Brewfile parses, git working tree clean. |
| `make update` | Upgrades brew/pipx/cargo/mas/tmux packages (brew upgrades node and its bundled npm) and re-dumps `Backup/Brewfile` so it matches reality. |
| `make backup` | Re-dumps `Backup/Brewfile` + `requirements.txt` and refreshes the repo-owned keys of `Backup/claude-settings.json` from the live file. |

The scripts in [`scripts/`](scripts) are zsh (`#!/usr/bin/env zsh`); the lint workflow runs `zsh -n` on each. `update.sh` deliberately skips `-e` so one failing updater doesn't abort the rest.

### Pre-commit hooks (optional)

The same checks the CI runs (`gitleaks`, `actionlint`, `zsh -n`, plus trailing-whitespace / EOF / YAML / merge-conflict) are available as pre-commit hooks. Opt-in per clone:

```sh
brew install pre-commit
pre-commit install
```

## Local Settings

### Shell

[Fish](home/dot_config/fish/config.fish) is the daily shell; [zsh](home/dot_zshrc) carries the same eza/zoxide/fzf/bat/starship setup. [Starship](https://starship.rs) handles the prompt with its default config.

### Editors

[Helix](home/dot_config/helix/config.toml) is `$EDITOR`; a classic [Vim](home/dot_vimrc) config covers the system `vim`.

### Multiplexer

Tmux config lives in [`tmux.conf`](home/dot_config/tmux/tmux.conf). Prefix is `C-Space`; `C-h/j/k/l` navigates panes (vim-aware), `M-h/j/k/l` resizes them. [Zellij](home/dot_config/zellij/config.kdl) and [herdr](home/dot_config/herdr/config.toml) are configured too.

### Terminal

[Ghostty](home/dot_config/ghostty/config).

### Other tools

[lazygit](home/dot_config/lazygit/config.yml), [Claude Code](home/dot_claude/CLAUDE.md) instructions and skills.

### Color scheme

Everything is [Dracula](https://draculatheme.com)!

## Fonts

[JetBrains Mono Nerd Font](https://github.com/ryanoasis/nerd-fonts/tree/master/patched-fonts/JetBrainsMono) — installed via the `font-jetbrains-mono-nerd-font` cask in `Backup/Brewfile`.

## Author

👤 **Ivan** — [@IvanWng97](https://github.com/IvanWng97)

## License

[MIT](LICENSE) — feel free to fork, copy, and rip out whatever's useful.

## Show your support

Give a ⭐️ if this project helped you!
