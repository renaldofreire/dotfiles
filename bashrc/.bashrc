#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

export TERMINAL=alacritty

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '
export EDITOR=nvim VISUAL=nvim
if [[ -r "$HOME/.task_aliases" ]]; then source "$HOME/.task_aliases"; fi
