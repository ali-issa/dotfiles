# Plugin settings must be set BEFORE the plugins load.

# ----- zsh-autosuggestions (fish ghost text) -----
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=200
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#555555'      # fish_color_autosuggestion

# ----- zsh-history-substring-search (fish up-arrow) -----
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND='fg=white,bg=8'   # fish_color_search_match
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND=''

# ----- zsh-syntax-highlighting, using your fish_color_* values -----
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[default]='fg=cyan'                 # fish_color_param
for _s in command builtin alias suffix-alias global-alias function precommand reserved-word arg0 hashed-command; do
  ZSH_HIGHLIGHT_STYLES[$_s]='fg=blue'                   # fish_color_command
done; unset _s
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=9'              # fish_color_error (brred)
ZSH_HIGHLIGHT_STYLES[path]='fg=cyan,underline'          # fish_color_valid_path
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=cyan,underline'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=cyan'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=cyan'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=yellow' # fish_color_quote
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=14'  # fish_color_escape
ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]='fg=14'
ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]='fg=14'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=14'                  # fish_color_operator
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=14'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=green'       # fish_color_end
ZSH_HIGHLIGHT_STYLES[redirection]='fg=cyan,bold'        # fish_color_redirection
ZSH_HIGHLIGHT_STYLES[comment]='fg=red'                  # fish_color_comment

# ----- antidote: static plugin bundle, regenerated only when the list changes -----
if [[ ! -d $ZDOTDIR/.antidote ]]; then
  command -v git >/dev/null &&
    git clone --depth=1 https://github.com/mattmc3/antidote.git "$ZDOTDIR/.antidote"
fi

if [[ -r $ZDOTDIR/.antidote/antidote.zsh ]]; then
  zsh_plugins="$ZDOTDIR/.zsh_plugins"
  fpath=("$ZDOTDIR/.antidote/functions" $fpath)
  autoload -Uz antidote
  if [[ ! ${zsh_plugins}.zsh -nt ${zsh_plugins}.txt ]]; then
    antidote bundle <"${zsh_plugins}.txt" >|"${zsh_plugins}.zsh"
  fi
  source "${zsh_plugins}.zsh"
  unset zsh_plugins
fi
