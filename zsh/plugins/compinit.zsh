# compinit with a cached dump: full security/fpath scan at most once a day,
# otherwise skip the check (-C). Run `zcomp-refresh` after adding completions.
() {
  setopt local_options extended_glob
  autoload -Uz compinit
  local dump="$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"
  [[ -d ${dump:h} ]] || mkdir -p ${dump:h}
  if [[ ! -s $dump || -n $dump(#qN.mh+24) ]]; then
    compinit -d "$dump"
    { zcompile "$dump" } &!
  else
    compinit -C -d "$dump"
  fi
}
