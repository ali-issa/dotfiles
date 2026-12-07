# ----- Navigation -----
setopt AUTO_CD              # type a directory name to cd into it (like fish)
setopt AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT   # `cd -<TAB>` = fish's dirh
setopt INTERACTIVE_COMMENTS # allow # comments at the prompt
setopt NO_BEEP
setopt NO_FLOW_CONTROL      # free up Ctrl-S / Ctrl-Q

# ----- Completion behavior -----
setopt COMPLETE_IN_WORD ALWAYS_TO_END

# ----- Word movement -----
# Treat / . - _ = as word boundaries so Alt-Backspace / Alt-arrows stop at
# path components, like fish.
WORDCHARS='*?[]~&;!#$%^(){}<>'

# ----- History (fish-like: shared, deduped, big) -----
HISTFILE="$XDG_STATE_HOME/zsh/history"
[[ -d ${HISTFILE:h} ]] || mkdir -p ${HISTFILE:h}
HISTSIZE=200000
SAVEHIST=200000
setopt EXTENDED_HISTORY       # store timestamps
setopt SHARE_HISTORY          # share across open terminals, write immediately
setopt HIST_IGNORE_ALL_DUPS   # a re-run command moves to the top instead of duplicating
setopt HIST_SAVE_NO_DUPS HIST_FIND_NO_DUPS
setopt HIST_IGNORE_SPACE      # leading space = don't record (same as fish)
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY            # show expansion of !! before running
