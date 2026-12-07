# ~/.config/zsh/.zshrc
# Profile startup with:  ZSH_PROFILE=1 zsh -i -c exit
[[ -n $ZSH_PROFILE ]] && zmodload zsh/zprof

for f in "$ZDOTDIR"/conf.d/*.zsh(N); do
  source "$f"
done
unset f

[[ -n $ZSH_PROFILE ]] && zprof
