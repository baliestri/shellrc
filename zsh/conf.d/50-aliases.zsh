#!/usr/bin/env zsh
# Conditional aliases for modern CLI tools.

alias reload='exec zsh'
alias g='git'

if (( $+commands[bat] )); then
  alias cat='bat --style=plain --paging=never'
fi
alias rcat='command cat'

if (( $+commands[rg] )); then
  alias grep='rg'
fi

if (( $+commands[hx] )); then
  alias vim='hx'
fi
