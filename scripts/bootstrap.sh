#!/usr/bin/env zsh
#
# Bootstrap a fresh macOS install:
#   1. Verify Xcode Command Line Tools
#   2. Install Homebrew (if missing) and ensure it's on PATH
#   3. Install chezmoi and apply the dotfiles; the first `chezmoi init` asks
#      for this machine's git name and email
#   4. Run scripts/install.sh (skip with SKIP_INSTALL=1)
#
# Usage:
#   cd ~/dotfiles && make bootstrap
#   # arguments are passed to `chezmoi init`, e.g. for a non-interactive run:
#   scripts/bootstrap.sh --promptString "Git name=…" --promptString "Git email=…"
#
# Idempotent — safe to re-run.

set -euo pipefail

RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
BLUE=$'\033[0;34m'
NC=$'\033[0m'

info() { print -r -- "${BLUE}==>${NC} $*"; }
ok()   { print -r -- "${GREEN}✓${NC} $*"; }
warn() { print -r -- "${YELLOW}!${NC} $*"; }
err()  { print -r -- "${RED}✗${NC} $*" >&2; }

SCRIPT_DIR="${0:A:h}"
REPO_DIR="${SCRIPT_DIR:h}"

# 1. Xcode Command Line Tools
if xcode-select -p >/dev/null 2>&1; then
	ok "Xcode Command Line Tools installed"
else
	err "Xcode Command Line Tools are required"
	info "Run this in another terminal, then re-run bootstrap:"
	info "    xcode-select --install"
	exit 1
fi

# 2. Homebrew
if ! command -v brew >/dev/null 2>&1; then
	info "Installing Homebrew..."
	NONINTERACTIVE=1 /bin/bash -c \
		"$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
if [[ -x /opt/homebrew/bin/brew ]]; then
	eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
	eval "$(/usr/local/bin/brew shellenv)"
fi
ok "Homebrew ready ($(brew --version | head -1))"

# 3. chezmoi
if ! command -v chezmoi >/dev/null 2>&1; then
	info "Installing chezmoi..."
	brew install chezmoi
fi
ok "chezmoi ready ($(chezmoi --version | cut -d, -f1))"

info "Applying dotfiles from $REPO_DIR"
chezmoi init --apply --source "$REPO_DIR" "$@"
ok "Dotfiles applied"

# 4. Install packages (skippable)
if [[ ${SKIP_INSTALL:-0} == 1 ]]; then
	warn "SKIP_INSTALL=1 — skipping scripts/install.sh"
else
	info "Running scripts/install.sh (rustup/brew/pip/fish/tpm)"
	"$SCRIPT_DIR/install.sh"
fi

print
ok "Bootstrap complete. Open a new terminal to pick up the new shell config."
