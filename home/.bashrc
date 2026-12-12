# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'

shot() {
  noctalia msg screenshot-fullscreen --save-to-file --no-freeze-screen --copy-to-clipboard --directory "$HOME/Pictures"
}

export PATH="$PATH:$HOME/.local/bin:$HOME/.spicetify"

eval "$(oh-my-posh init bash --config ~/.config/oh-my-posh/everforest.omp.json)"
fastfetch
