DOT_SCRIPTS = ./scripts

.DEFAULT_GOAL := help

.PHONY: help bootstrap backup install update doctor

help:  ## Show this help
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

bootstrap:  ## Fresh-machine setup: brew + chezmoi init --apply + make install
	@echo "~>> [[ Bootstrapping fresh machine ]] <<~"
	@echo
	@$(DOT_SCRIPTS)/bootstrap.sh

update:  ## Upgrade brew/npm/pipx/cargo/mas packages and refresh Brewfile
	@echo "~>> [[ Updating ]] <<~"
	@echo
	@$(DOT_SCRIPTS)/update.sh

backup:  ## Re-dump package lists and repo-owned Claude settings into Backup/
	@echo "~>> [[ Backing up ]] <<~"
	@echo
	@$(DOT_SCRIPTS)/backup.sh

install:  ## Install all packages from Backup/ (rustup/brew/pip/fish/tpm)
	@echo "~>> [[ Installing ]] <<~"
	@echo
	@$(DOT_SCRIPTS)/install.sh

doctor:  ## Run all repo health checks (script syntax, chezmoi verify, Brewfile, git state)
	@$(DOT_SCRIPTS)/doctor.sh
