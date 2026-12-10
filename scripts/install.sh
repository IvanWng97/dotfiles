#!/usr/bin/env zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
BACKUP_DIR="${SCRIPT_DIR:h}/Backup"
BREWFILE="$BACKUP_DIR/Brewfile"

echo "------------------------------------"
echo "- Installing BREW bundle           -"
echo "------------------------------------"
# Covers taps, formulas, casks, mas and vscode extensions in one manifest.
if command -v brew >/dev/null 2>&1 && [ -f "$BREWFILE" ]; then
	brew bundle install --file="$BREWFILE"
else
	echo "skip: brew not installed or $BREWFILE missing"
fi

echo "------------------------------------"
echo "- Setting RUST default toolchain   -"
echo "------------------------------------"
# rustup comes from the Brewfile keg-only (it conflicts with brew's rust), so
# its proxies are not on this script's PATH; the shell configs add them.
export PATH="/opt/homebrew/opt/rustup/bin:$PATH"
rustup default stable

echo "------------------------------------"
echo "- Installing FISH plugins          -"
echo "------------------------------------"
# fisher comes from the Brewfile and reads ~/.config/fish/fish_plugins;
# `fisher update` installs everything in it.
if command -v fish >/dev/null 2>&1 && [ -f "$HOME/.config/fish/fish_plugins" ]; then
	fish -c "fisher update"
else
	echo "skip: fish not installed or fish_plugins not applied"
fi

echo "------------------------------------"
echo "- Installing TPM                   -"
echo "------------------------------------"
TPM_DIR="$HOME/.config/tmux/plugins/tpm"
if [ ! -d "$TPM_DIR" ]; then
	git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
fi
"$TPM_DIR/bin/install_plugins"
