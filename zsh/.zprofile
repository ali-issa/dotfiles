# ~/.config/zsh/.zprofile — login-shell environment (ported from config.fish).
# Runs once per login shell; child shells inherit everything exported here.

# ----- Homebrew (static equivalent of `brew shellenv`, no subprocess) -----
export HOMEBREW_PREFIX=/opt/homebrew
export HOMEBREW_CELLAR=/opt/homebrew/Cellar
export HOMEBREW_REPOSITORY=/opt/homebrew
export HOMEBREW_NO_AUTO_UPDATE=1

# ----- General -----
export EDITOR=nvim VISUAL=nvim
export ANDROID_HOME="$HOME/Library/Android/sdk"
export BUN_INSTALL="$HOME/.bun"
export PNPM_HOME="$HOME/Library/pnpm"
export NODE_OPTIONS="--max-old-space-size=4096"
export AICHAT_CONFIG_DIR="$XDG_CONFIG_HOME/aichat"
export OLLAMA_ORIGINS="app://obsidian.md*"
export BAO_ADDR="https://secrets.netvark.cloud"

# ----- Claude -----
export CLAUDE_CODE_EFFORT_LEVEL=ultracode
export CLAUDE_AUTOCOMPACT_PCT_OVERRIDE=40

# API keys + aider/ollama settings come from mise ([env] in ~/.config/mise/config.toml,
# sops-encrypted). Node/Java/Ruby versions are also managed by mise.

# ----- PATH -----
# typeset -U = keep first occurrence only (zsh's answer to fish_add_path).
typeset -U path fpath
path=(
  ${REX_BIN_DIR:+$REX_BIN_DIR}
  $HOME/.local/bin
  $HOME/.local/share/mise/shims     # non-interactive fallback; `mise activate` takes over in .zshrc
  $PNPM_HOME
  $BUN_INSTALL/bin
  $HOME/.deno/bin
  $HOME/go/bin
  $HOME/.cargo/bin
  $HOME/.laravel/bin
  /opt/homebrew/opt/php@8.2/bin
  /opt/homebrew/opt/php@8.2/sbin
  $HOME/development/flutter/bin
  /opt/homebrew/bin
  /opt/homebrew/sbin
  $path
  $HOME/.composer/vendor/bin
  $HOME/.foundry/bin
  $HOME/.antigravity/antigravity/bin
  $HOME/.codeium/windsurf/bin
  $ANDROID_HOME/emulator
  $ANDROID_HOME/platform-tools
  $ANDROID_HOME/tools
  $ANDROID_HOME/tools/bin
  $HOME/.cache/lm-studio/bin
  $HOME/.docker/bin
)
path=($^path(N-/))   # drop entries that don't exist
export PATH
