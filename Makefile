.DEFAULT_GOAL := help

PYTHON_VERSION=3.14.8
NODE_VERSION=24.21.0

# Bash supplies pipefail for installer pipelines and plugin verification.
# The exported PATH exposes tools installed by earlier setup targets.
# Explicit PATH= prefixes also make GNU Make 3.81 resolve newly installed tools.
SHELL := /bin/bash
export PATH := $(HOME)/.local/bin:$(HOME)/.cargo/bin:$(HOME)/.bun/bin:$(HOME)/.pyenv/shims:$(HOME)/.pyenv/bin:$(HOME)/.nodenv/shims:$(HOME)/.nodenv/bin:$(HOME)/.npm-global/bin:/opt/homebrew/bin:/usr/local/bin:/home/linuxbrew/.linuxbrew/bin:$(PATH)

# Each setup step depends on the preceding steps, even when make is run with -j.
.NOTPARALLEL: setup

.PHONY: setup
setup: install-prerequisites \
  install-dotfiles \
  install-packages \
  install-config-packages \
  install-tmux \
  install-pyenv-python \
  install-nodenv-node \
  install-rust \
  install-fzf \
  relink-dotfiles \
  install-lazyvim \
  post-install \
  install-integrations \
  install-containers ## Install development environment

# Bootstrap OS packages and Homebrew before any package or runtime targets.
.PHONY: install-prerequisites
install-prerequisites: ## Install system prerequisites and Homebrew
	@bash scripts/install-prerequisites.sh

.PHONY: post-install
post-install: ## Post installation steps
	@printf "\033[92m=========Post installation steps=========\033[0m\n\n"
	@PATH="$(PATH)" bat cache --build

.PHONY: install-dotfiles
install-dotfiles: ## Install dotfiles
	@printf "\033[92m=========Install dotfiles=========\033[0m\n\n"
	@./install.sh


.PHONY: install-packages
install-packages: install-brew-casks install-brew-packages ## Install all tools and packages

.PHONY: install-brew-casks
install-brew-casks: ## Install brew casks (macOS only; skipped on Linux)
	@printf "\033[92m=========Install brew casks=========\033[0m\n\n"
	@if [ "$$(uname)" = "Darwin" ]; then \
		brew install --cask \
			lulu \
			font-hack-nerd-font \
			transmission \
			localsend \
			driceroland/tap/search; \
	else \
		echo "skipping brew casks on $$(uname) (macOS-only)"; \
	fi


.PHONY: install-brew-packages
install-brew-packages: ## Install brew packages
	@printf "\033[92m=========Install brew packages=========\033[0m\n\n"
	@PATH="$(PATH)" brew install \
	  tmux \
	  tmux-xpanes \
	  golang \
	  eza \
	  urlview \
	  ripgrep \
	  jq \
	  gh \
	  markdownlint-cli \
	  codespell \
	  shellcheck \
	  cocoapods \
	  bat \
	  tealdeer \
	  gnu-sed \
	  exiftool \
	  yazi \
	  ffmpegthumbnailer \
	  sevenzip \
	  poppler \
	  fd \
	  zoxide \
	  imagemagick \
	  font-symbols-only-nerd-font \
	  neovim \
	  tree-sitter-cli \
	  llama.cpp

# Install configured applications, including macOS-specific packages.
.PHONY: install-config-packages
install-config-packages: ## Install tools and applications used by the configs
	@PATH="$(PATH)" brew install bun docker docker-compose lazygit lazydocker
	@if [ "$$(uname)" = "Darwin" ]; then \
		brew install blueutil ffmpeg libpq mpv yt-dlp reattach-to-user-namespace \
		  openssl@3 readline sqlite xz zlib tcl-tk pkgconf && \
		brew install --cask ghostty google-chrome hammerspoon temurin && \
		brew install --cask libracoder/kiri/kiri && \
		version="$$(sw_vers -productVersion)" && \
		IFS=. read -r macos_major macos_minor _ <<< "$$version" && \
		if [ "$$macos_major" -gt 26 ] || { [ "$$macos_major" -eq 26 ] && [ "$$macos_minor" -ge 4 ]; }; then \
			brew install incoai/tap/splash; \
		else \
			echo "skipping Splash (requires macOS 26.4 or newer)"; \
		fi; \
	elif [ "$$(uname)" = "Linux" ]; then \
		brew install zig; \
	fi

.PHONY: install-tmux
install-tmux: install-tmux-plugin-manager install-tmux-plugins update-tmux-plugins ## Install tmux and plugins

# Reuse existing plugin-manager state instead of deleting it on every setup.
.PHONY: install-tmux-plugin-manager
install-tmux-plugin-manager: ## Install tmux plugin manager
	@printf "\033[92m=========Install tmux plugin manager=========\033[0m\n\n"
	@if [ ! -x "$(HOME)/.tmux/plugins/tpm/bin/install_plugins" ]; then \
		git clone https://github.com/tmux-plugins/tpm "$(HOME)/.tmux/plugins/tpm"; \
	fi

# TPM can return success despite a missing plugin, so verify each configured one.
.PHONY: install-tmux-plugins
install-tmux-plugins: ## Install tmux plugins
	@printf "\033[92m=========Install tmux plugins=========\033[0m\n\n"
	@${HOME}/.tmux/plugins/tpm/bin/install_plugins
	@set -o pipefail; grep "^set -g @plugin '" "$(HOME)/.tmux.conf" | cut -d "'" -f 2 | \
		while IFS= read -r repository; do \
			name="$${repository##*/}"; \
			[ -d "$(HOME)/.tmux/plugins/$$name" ] || { echo "error: tmux plugin $$name was not installed" >&2; exit 1; }; \
		done

.PHONY: update-tmux-plugins
update-tmux-plugins: ## Update tmux plugins
	@printf "\033[92m=========Update tmux plugins=========\033[0m\n\n"
	@${HOME}/.tmux/plugins/tpm/bin/update_plugins all

.PHONY: install-pyenv-python
install-pyenv-python: install-pyenv install-python install-python-packages ## Install pyenv and python

# Keep existing pyenv installations and fail rather than overwrite incomplete ones.
# The shell configuration also requires the pyenv-virtualenv plugin.
.PHONY: install-pyenv
install-pyenv: ## Install pyenv
	@printf "\033[92m=========Install pyenv=========\033[0m\n\n"
	@if [ ! -x "$(HOME)/.pyenv/bin/pyenv" ]; then \
		if [ -e "$(HOME)/.pyenv" ]; then echo "error: existing ~/.pyenv has no pyenv executable" >&2; exit 1; fi; \
		set -o pipefail; curl -fsSL https://github.com/pyenv/pyenv-installer/raw/master/bin/pyenv-installer | bash; \
	fi
	@if ! "$(HOME)/.pyenv/bin/pyenv" commands | grep -qx virtualenv-init; then \
		if [ -e "$(HOME)/.pyenv/plugins/pyenv-virtualenv" ]; then echo "error: existing pyenv-virtualenv plugin is incomplete" >&2; exit 1; fi; \
		mkdir -p "$(HOME)/.pyenv/plugins"; \
		git clone --depth 1 https://github.com/pyenv/pyenv-virtualenv.git "$(HOME)/.pyenv/plugins/pyenv-virtualenv"; \
	fi

# Include shims so subsequent package commands use the selected Python.
PYENV_PATH="${HOME}/.pyenv/bin:${HOME}/.pyenv/shims:${PATH}"
# Reuse the pinned version, select it globally, and check build-dependent modules.
.PHONY: install-python
install-python: ## Install python
	@printf "\033[92m=========Install python=========\033[0m\n\n"
	@PATH=$(PYENV_PATH) pyenv install --skip-existing ${PYTHON_VERSION}
	@PATH=$(PYENV_PATH) pyenv global ${PYTHON_VERSION}
	@"$(HOME)/.pyenv/versions/$(PYTHON_VERSION)/bin/python" -c 'import ssl, sqlite3, bz2, lzma, readline, tkinter' || \
		{ echo "error: Python $(PYTHON_VERSION) is missing a required standard-library module; rebuild it with pyenv, then rerun make setup" >&2; exit 1; }

.PHONY: install-python-packages
install-python-packages: ## Install python global packages
	@printf "\033[92m=========Install python global packages=========\033[0m\n\n"
	@"$(HOME)/.pyenv/versions/$(PYTHON_VERSION)/bin/python" -m pip install flake8 mypy pylint black ipython pyright yapf

.PHONY: install-nodenv-node
install-nodenv-node: install-nodenv install-node set-npm-global-directory install-node-packages  ## Install nodenv and node

NODENV_PATH="${HOME}/.nodenv/bin:${HOME}/.nodenv/shims:${PATH}"
# Preserve an existing nodenv; install its node-build plugin when absent.
.PHONY: install-nodenv
install-nodenv: ## Install nodenv
	@printf "\033[92m=========Install nodenv=========\033[0m\n\n"
	@if ! command -v nodenv >/dev/null 2>&1; then \
		if [ -e "$(HOME)/.nodenv" ]; then echo "error: existing ~/.nodenv has no nodenv executable" >&2; exit 1; fi; \
		git clone --depth 1 https://github.com/nodenv/nodenv.git "$(HOME)/.nodenv"; \
	fi
	@if ! nodenv commands | grep -qx install; then \
		mkdir -p "$(HOME)/.nodenv/plugins"; \
		git clone --depth 1 https://github.com/nodenv/node-build.git "$(HOME)/.nodenv/plugins/node-build"; \
	fi

# Reuse the pinned Node installation and select it for the current user.
.PHONY: install-node
install-node: ## Install node
	@printf "\033[92m=========Install node=========\033[0m\n\n"
	@PATH=$(NODENV_PATH) nodenv install --skip-existing ${NODE_VERSION}
	@PATH=$(NODENV_PATH) nodenv global ${NODE_VERSION}

# Allow repeat setup without replacing the user's global npm directory.
.PHONY: set-npm-global-directory
set-npm-global-directory: ## Install npm global directory
	@printf "\033[92m=========Set npm global directory=========\033[0m\n\n"
	@mkdir -p "$(HOME)/.npm-global"
	@PATH=$(NODENV_PATH) npm config set prefix "$(HOME)/.npm-global"

.PHONY: install-node-packages
install-node-packages: ## Install node packages
	@printf "\033[92m=========Install npm packages=========\033[0m\n\n"
	@PATH=$(NODENV_PATH) npm install -g nodemon

# Preserve rustup state, repair a missing toolchain, and install configured components.
.PHONY: install-rust
install-rust: ## Install rust
	@printf "\033[92m=========Install rust=========\033[0m\n\n"
	@if ! command -v rustup >/dev/null 2>&1; then \
		set -o pipefail; curl -fsSL https://sh.rustup.rs | sh -s -- -y --no-modify-path; \
	fi
	@PATH="$(PATH)" rustup show active-toolchain >/dev/null 2>&1 || PATH="$(PATH)" rustup toolchain install stable --default
	@PATH="$(PATH)" rustc --version >/dev/null 2>&1 || PATH="$(PATH)" rustup toolchain install
	@PATH="$(PATH)" rustup component add rust-analyzer clippy rustfmt

# Reuse fzf and generate shell integration without editing the user's rc files.
.PHONY: install-fzf
install-fzf: ## Install fzf
	@printf "\033[92m=========Install fzf=========\033[0m\n\n"
	@if [ ! -x "$(HOME)/.fzf/install" ]; then \
		if [ -e "$(HOME)/.fzf" ]; then echo "error: existing ~/.fzf has no installer" >&2; exit 1; fi; \
		git clone --depth 1 https://github.com/junegunn/fzf.git "$(HOME)/.fzf"; \
	fi
	@"$(HOME)/.fzf/install" --all --no-update-rc

.PHONY: relink-dotfiles
relink-dotfiles: ## Re-apply all dotbot links
	@printf "\033[92m=========Re-apply dotfiles links=========\033[0m\n\n"
	@./install.sh

# Install the default LazyVim plugins after linking the config and installing tools.
.PHONY: install-lazyvim
install-lazyvim: ## Install and verify LazyVim plugins
	@if [ ! -L "$(HOME)/.config/nvim" ] || [ "$$(cd "$(HOME)/.config/nvim" && pwd -P)" != "$$(cd nvim && pwd -P)" ]; then \
		echo "error: run make install-dotfiles before installing LazyVim" >&2; exit 1; \
	fi
	@PATH="$(PATH)" XDG_CONFIG_HOME="$(HOME)/.config" NVIM_APPNAME=nvim nvim --headless "+luafile scripts/check-lazyvim.lua" +qa

# Configure application integrations after their packages and dotfiles exist.
.PHONY: install-integrations
install-integrations: ## Install configured application integrations
	@bash scripts/install-integrations.sh

# Start the platform's container engine and verify its Docker-compatible API.
.PHONY: install-containers
install-containers: ## Start and verify the configured container engine
	@bash scripts/install-containers.sh

.PHONY: help
# got from :https://marmelab.com/blog/2016/02/29/auto-documented-makefile.html
# but disallow underscore in command names as we want some private to have format "_command-name"
help: ## print command reference, same as just `make`
	@printf "  Welcome to \033[94mpackage install\033[0m command refference.\n"
	@printf "  Usage:\n    \033[94mmake <target> [..arguments]\033[0m\n\n  Targets:\n"
	@grep -E '^[a-zA-Z-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "    \033[94m%-20s\033[0m\t%s\n", $$1, $$2}'
