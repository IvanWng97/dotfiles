#!/usr/bin/env zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
BACKUP_DIR="${SCRIPT_DIR:h}/Backup"
BREWFILE="$BACKUP_DIR/Brewfile"
PIPFILE="$BACKUP_DIR/requirements.txt"
CLAUDE_SETTINGS="$BACKUP_DIR/claude-settings.json"

mkdir -p "$BACKUP_DIR"

# Every dump overwrites its manifest in place; a missing tool leaves the
# committed file untouched instead of deleting it.

echo "---------------------------------"
echo "- Dumping BREW bundle           -"
echo "---------------------------------"
# Covers taps, formulas, casks, mas, vscode extensions, cargo and npm
# packages in one manifest.
if command -v brew >/dev/null 2>&1; then
	brew bundle dump --force --file="$BREWFILE"
else
	echo "skip: brew not installed"
fi

echo "---------------------------------"
echo "- Dumping PIP packages          -"
echo "---------------------------------"
if command -v pip3 >/dev/null 2>&1; then
	pip3 freeze >"$PIPFILE"
else
	echo "skip: pip3 not installed"
fi

echo "---------------------------------"
echo "- Syncing Claude settings       -"
echo "---------------------------------"
# The repo owns the top-level keys already in Backup/claude-settings.json
# (chezmoi's modify_settings.json merges them back on apply); refresh their
# values from the live file. Add a key to that file by hand to bring it
# under the repo.
if [ -f "$HOME/.claude/settings.json" ]; then
	jq --slurpfile owned "$CLAUDE_SETTINGS" \
		'with_entries(select(.key as $k | $owned[0] | has($k)))' \
		"$HOME/.claude/settings.json" >"$CLAUDE_SETTINGS.tmp"
	mv "$CLAUDE_SETTINGS.tmp" "$CLAUDE_SETTINGS"
else
	echo "skip: ~/.claude/settings.json missing"
fi
