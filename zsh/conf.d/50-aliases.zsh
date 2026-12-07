# Ported from config.fish + fish/functions (simple wrappers become aliases so
# completion "just works" — zsh completes through aliases automatically).

alias ls='ls -G'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'

if (( $+commands[eza] )); then
  alias lld='eza -l -g --icons'
  alias lla='lld -a'
  alias ll="eza -l -snew --no-permissions --no-user --no-filesize --icons --time-style 'long-iso'"
fi

alias vi=nvim
alias ask=aichat
alias oc=opencode

# Claude
alias c='claude agents --effort max'
alias claudeb='CLAUDE_CONFIG_DIR=$HOME/.claude-barmejon claude'
alias claudeb2='CLAUDE_CONFIG_DIR=$HOME/.claude-barmejon-2 claude'

# Python (uv venvs)
alias sv='source .venv/bin/activate'

# Java: per-shell JDK switch via mise (replaces java-17.fish / java-23.fish).
# Per-project: `mise use java@corretto-17` writes it to mise.toml.
alias java-17='mise shell java@corretto-17'
alias java-23='mise shell java@openjdk-23'
