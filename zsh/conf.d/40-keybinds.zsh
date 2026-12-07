bindkey -e   # emacs-style line editing (fish default)

# Up/Down: search history by what you've already typed (fish behavior)
for _k in '^[[A' '^[OA' ${terminfo[kcuu1]}; do bindkey "$_k" history-substring-search-up;   done
for _k in '^[[B' '^[OB' ${terminfo[kcud1]}; do bindkey "$_k" history-substring-search-down; done
bindkey '^P' history-substring-search-up
bindkey '^N' history-substring-search-down
unset _k

# Ctrl/Alt + arrows move by word. Right/End/Ctrl-F accept the whole suggestion,
# Alt-Right / Alt-F accept one word of it (zsh-autosuggestions defaults).
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^[[1;3D' backward-word
bindkey '^[f'     forward-word
bindkey '^[b'     backward-word

# Home / End / Delete
[[ -n ${terminfo[khome]} ]] && bindkey "${terminfo[khome]}" beginning-of-line
[[ -n ${terminfo[kend]}  ]] && bindkey "${terminfo[kend]}"  end-of-line
[[ -n ${terminfo[kdch1]} ]] && bindkey "${terminfo[kdch1]}" delete-char
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line

# Alt-E / Ctrl-X Ctrl-E: edit the command line in $EDITOR (fish: Alt-E)
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^[e'   edit-command-line
bindkey '^X^E' edit-command-line

# Alt-S: toggle `sudo` in front of the command (fish: Alt-S)
_toggle-sudo() {
  [[ -z $BUFFER ]] && zle up-history
  if [[ $BUFFER == sudo\ * ]]; then
    BUFFER=${BUFFER#sudo }; (( CURSOR = CURSOR > 5 ? CURSOR - 5 : 0 ))
  else
    BUFFER="sudo $BUFFER"; (( CURSOR += 5 ))
  fi
}
zle -N _toggle-sudo
bindkey '^[s' _toggle-sudo

# Alt-H: man page / help for the current command (fish: Alt-H)
(( ${+aliases[run-help]} )) && unalias run-help
autoload -Uz run-help run-help-git run-help-sudo
bindkey '^[h' run-help

# Shift-Tab: previous completion
bindkey '^[[Z' reverse-menu-complete
