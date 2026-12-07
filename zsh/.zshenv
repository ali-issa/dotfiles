# ~/.zshenv — read by every zsh, so keep it tiny.
# All real config lives in $ZDOTDIR (~/.config/zsh). PATH is set in
# $ZDOTDIR/.zprofile because macOS /etc/zprofile (path_helper) would reorder it.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
