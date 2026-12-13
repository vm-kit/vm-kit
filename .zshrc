export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="awesomepanda"

plugins=(git zsh-autosuggestions)

bindkey '^ ' autosuggest-accept
bindkey '^n' forward-word

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=15'
export PATH="/opt/nvim-linux-x86_64/bin:$PATH"

source $ZSH/oh-my-zsh.sh
