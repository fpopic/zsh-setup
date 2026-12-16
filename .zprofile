typeset -U path PATH

eval "$(/opt/homebrew/bin/brew shellenv)"

export PATH="/opt/homebrew/opt/gnu-getopt/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

[[ -f "$HOME/.zprofile.local" ]] && source "$HOME/.zprofile.local"
