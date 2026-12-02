
eval "$(starship init zsh)"

HISTFILE=/dev/null
SAVEHIST=0
HISTSIZE=200

# Show Fastfetch once per interactive shell, if installed
if [[ -o interactive ]] && [[ -z ${FASTFETCH_SHOWN:-} ]] && (( $+commands[fastfetch] )); then
  typeset -g FASTFETCH_SHOWN=1
  print '\n'
  fastfetch
fi

# Initialize the Zsh completion system
autoload -Uz compinit
compinit

# Load the completion module for menu control
zmodload zsh/complist

# Start interactive menu selection with Tab
zstyle ':completion:*' menu select

# High-contrast color for the selected completion item
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS} "ma=48;5;33;38;5;255;1"

# Tab moves forward; Shift+Tab moves backward in the selection menu
bindkey -M menuselect '^I' menu-complete
bindkey -M menuselect '[Z' reverse-menu-complete

alias ff='clear && printf "\n\n" && fastfetch'

