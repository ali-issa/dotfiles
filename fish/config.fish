# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/aliissa/.docker/bin"
# End of Docker Desktop section.

# ===== BASIC SETUP =====
# Remove Fish greeting
set -g fish_greeting

# Claude
set -gx CLAUDE_CODE_EFFORT_LEVEL ultracode
set -gx CLAUDE_AUTOCOMPACT_PCT_OVERRIDE 40

# Android SDK
set -gx ANDROID_HOME ~/Library/Android/sdk
set -gx PATH $PATH $ANDROID_HOME/emulator
set -gx PATH $PATH $ANDROID_HOME/tools
set -gx PATH $PATH $ANDROID_HOME/tools/bin
set -gx PATH $PATH $ANDROID_HOME/platform-tools

if status is-interactive
    # Commands to run in interactive sessions can go here
end

# Source additional configuration files
if test -f ~/.config/fish/credentials.fish
    source ~/.config/fish/credentials.fish
end

if test -f ~/.config/fish/aider.fish
    source ~/.config/fish/aider.fish
end

# ===== SHELL APPEARANCE =====
# Initialize starship prompt
starship init fish | source

# ===== ALIASES =====
# Use eza for better ls experience if available
if type -q eza
  alias lld "eza -l -g --icons"
  alias lla "lld -a"
  alias ll "eza -l -snew --no-permissions --no-user --no-filesize --icons --time-style 'long-iso'"
end

# ===== UTILITY FUNCTIONS =====
function ask
    aichat $argv
end

function oc --wraps opencode --description 'alias oc=opencode'
    opencode $argv
end

# ===== UTILITY FUNCTIONS =====
function c --wraps claude --description 'alias c=claude'
    claude agents --effort max $argv
end


# ===== PROGRAMMING LANGUAGES =====
# Go configuration
set -gx PATH $HOME/go/bin $PATH
set -gx AICHAT_CONFIG_DIR $HOME/.config/aichat

# Python - pyenv (uncomment if needed)
# pyenv init - | source

 # Java configuration
# Default to SDKMAN's current candidate (managed via `sdk default java <version>` or
# `ln -sfn` against ~/.sdkman/candidates/java/current). Per-session overrides live in
# ~/.config/fish/functions/java-17.fish, java-23.fish, java-25.fish.
set -gx JAVA_HOME ~/.sdkman/candidates/java/current
fish_add_path -p $JAVA_HOME/bin

# Bun JavaScript runtime
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH
set -gx NODE_OPTIONS "--max-old-space-size=4096"

# ===== PACKAGE MANAGERS =====
# brew
set -gx HOMEBREW_NO_AUTO_UPDATE 1

# pnpm
set -gx PNPM_HOME "$HOME/Library/pnpm"
if not string match -q -- $PNPM_HOME $PATH
  set -gx PATH "$PNPM_HOME" $PATH
end

# pipx binaries
set PATH $PATH $HOME/.local/bin

# ===== DEVELOPMENT TOOLS =====
# Ollama for Obsidian integration
set -x OLLAMA_ORIGINS "app://obsidian.md*"

# LM Studio CLI
set -gx PATH $PATH $HOME/.cache/lm-studio/bin

# ===== CLOUD TOOLS =====
# Google Cloud SDK
if test -f "$HOME/Downloads/google-cloud-sdk/path.fish.inc"
    source "$HOME/Downloads/google-cloud-sdk/path.fish.inc"
end
set -gx PATH /opt/homebrew/opt/php@8.2/bin $PATH
set -gx PATH /opt/homebrew/opt/php@8.2/sbin $PATH

# Added by LM Studio CLI (lms)
set -gx PATH $PATH /Users/aliissa/.cache/lm-studio/bin
# End of LM Studio CLI section


# Added by `rbenv init` on Sun Aug 24 16:32:54 PDT 2025
status --is-interactive; and rbenv init - --no-rehash fish | source


fish_add_path -a "/Users/aliissa/.foundry/bin"

# Added by Antigravity
fish_add_path /Users/aliissa/.antigravity/antigravity/bin


# Added by Antigravity CLI installer
set -gx PATH "/Users/aliissa/.local/bin" $PATH

# ===== FLUTTER / DART =====
# Manual SDK install at ~/development/flutter (bundles dartls + `dart format`).
fish_add_path $HOME/development/flutter/bin

# OpenBao
set -gx BAO_ADDR https://secrets.netvark.cloud
