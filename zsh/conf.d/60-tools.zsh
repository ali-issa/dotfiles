# mise: runtimes (node/java/ruby) + encrypted env vars, switched per directory.
(( $+commands[mise] )) && eval "$(mise activate zsh)"

# fzf: Ctrl-R history, Ctrl-T files, Alt-C directories (same as fish setup)
if (( $+commands[fzf] )); then
  export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --exclude .git'
  export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
  export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
  export FZF_ALT_C_COMMAND='fd --type d --strip-cwd-prefix --hidden --exclude .git'
  export FZF_ALT_C_OPTS="--preview 'eza -1 --color=always --icons {}'"
  source <(fzf --zsh)
fi

# zoxide: `z foo` jumps to your most frecent match
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# Prompt (same ~/.config/starship.toml as fish)
(( $+commands[starship] )) && eval "$(starship init zsh)"
