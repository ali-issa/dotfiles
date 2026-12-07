# Autoloaded functions: one file per function in $ZDOTDIR/functions, loaded on
# first use — the zsh equivalent of ~/.config/fish/functions.
fpath=(
  $ZDOTDIR/functions
  $ZDOTDIR/completions          # generated/cached completions (see zcomp-refresh)
  $HOMEBREW_PREFIX/share/zsh/site-functions
  $fpath
)
autoload -Uz $ZDOTDIR/functions/*(.N:t)
