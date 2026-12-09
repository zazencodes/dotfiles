# Dotfiles Repository

This repository stores configuration files centrally and symlinks them to their appropriate locations on the target macOS system. 

## Agent Guidelines

- Any edits made to the configurations in this repository should adhere to the existing formatting and structure where appropriate.
- When adding new scripts to `bin`, remind the user to run the symlinking script afterwards.

### Documentation

- **`README.md`**: Keep minimal. Update ONLY to sync setup commands (e.g., symlinks); avoid adding general documentation here.
- **`AGENTS.md`**: Keep this file in sync as well.

## High-Level Architecture

- **Standalone Configurations:** Configurations like `.zshrc`, `.tmux.conf`, and `.gitconfig` sit at the root and track directly to `~`.
- **Directory Configurations:** Configurations like `nvim/`, `ghostty/` and `alacritty/` track to `~/.config/`.
- **Scripts and Binaries:** Small executable scripts live in `bin/` (symlinked to `~/bin`).
- **Symlinking Script:** `symlink_dotfiles.sh` is a helper script used to symlink the scripts in `bin`.

## Component Overview

### Shell and Terminal Multiplexing
- **`.zshrc`**: The primary Zsh shell configuration, handling aliases, environment variables, initialization of tools, and loading credentials.
  - Baseline secrets are loaded globally from `~/.secrets/global.sh`.
  - Private aliases live in `.zshrc.private`, which `.zshrc` sources if it exists. It is gitignored and exists only on Alex's Mac, so it isn't in this public repo and doesn't carry over to a new machine. Put any alias that names a client or private project there, never in `.zshrc`.
  - On-demand provider API keys (`openai`, `anthropic`, `gemini`, `opencode`, `serpapi`) live in `~/.secrets/` and are toggled via `load-<provider>` and `clear-<provider>` aliases, or scoped to a single command via `with-secrets VAR1 [VAR2...] -- <cmd>` (e.g. `pi` is wrapped with `with-secrets OPENCODE_API_KEY -- pi`).
- **`.p10k.zsh`**: Powerlevel10k theme configuration for styling the Zsh prompt.
- **`.tmux.conf`**: Configuration for tmux, optimizing keybinds, status bar aesthetics, and plugins.
- **`ghostty/`**: Configuration for the Ghostty terminal emulator (specifically `config`).
  - Cursor shaders live in `ghostty/shaders/`.
  - To turn cursor shaders **ON**, ensure these lines are present and uncommented in `ghostty/config`:
    - `custom-shader = shaders/cursor_warp.glsl`
    - `custom-shader = shaders/ripple_cursor.glsl`
    - `custom-shader-animation = always`
  - To turn cursor shaders **OFF**, comment out or remove those three lines from `ghostty/config`; do not delete the shader files.
  - After changing shader state, validate with `ghostty +validate-config --config-file=ghostty/config` and reload/restart Ghostty.
- **`alacritty/`**: Configuration for the Alacritty GPU-accelerated terminal emulator (specifically `alacritty.toml`).

### macOS Environment & Automation
- **`.aerospace.toml`**: Settings for AeroSpace, a macOS tiling window manager. This controls window layouts and keyboard-driven window management. Hotkeys are documented in `docs/aerospace.md`; keep it in sync with `.aerospace.toml`.
- **`hammerspoon/`**: Contains Lua scripts (`init.lua`) for Hammerspoon, a powerful macOS desktop automation tool. Hotkeys are documented in `docs/hammerspoon.md`; keep it in sync with `init.lua`.
- **`karabiner-elements/`**: JSON configuration (`karabiner.json`) for advanced keyboard remapping via Karabiner-Elements.

### Editor
- **`nvim/`**: A fully-featured Neovim setup. It includes a `lazy-lock.json` file indicating the use of the `lazy.nvim` plugin manager, along with `lua/`, `queries/`, and `spell/` directories for extensive customization.

### Custom Scripts (`bin/`)
The `bin/` directory contains helper shell scripts meant to be placed in the user's `$PATH`.
- **`on`**: Script built specifically to automate creating notes directly into the user's Obsidian (`AzathHouse`) inbox.
- **`og`**: Legacy script from the 2024 ZazenCodes YouTube video; disabled in 2026 with historical context.
- **`tmux-open-link`**: Opens web links from each visible pane’s current viewport, including scrolled tmux history, in Main Chrome (`prefix + u`).
- **`tmux-open-path`**: Opens visible local files and directories in their default macOS apps (`prefix + o`), resolving relative paths against each pane's current directory.

### AI Tooling
- **`llm/`**: Contains prompt templates intended to be symlinked to `~/Library/Application Support/io.datasette.llm`, configuring the LLM CLI tool.
