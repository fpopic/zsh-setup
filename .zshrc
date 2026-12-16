# Deduplicate PATH entries automatically
typeset -U path PATH

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="half-life-fpopic"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
plugins=(
    git
    docker
    docker-compose
    kubectl
    gcloud
    zsh-autosuggestions
    zsh-history-substring-search
    cmdtime
    virtualenv
    zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

# Git aliases & helpers
alias gits='git status'
alias gitp='git pull origin HEAD'
alias gito+='git add .;git commit --amend --no-edit; git push origin +HEAD'
alias gitf+='git add .;git commit --amend --no-edit; git push fork +HEAD'
function gitsq() {
    git reset "$(git merge-base "$1" "$(git branch --show-current)")"
}

# List loaded SSH agent keys with their public key filenames
# https://unix.stackexchange.com/a/566474/171941
function ssh-ls() {
    while read -r line; do
        for file in ~/.ssh/*.pub; do
            printf "%s %s\n" "$(ssh-keygen -lf "$file" | awk '{$1=""}1')" "$file"
        done | column -t | grep --color=auto "$line" || echo "$line"
    done < <(ssh-add -l | awk '{print $2}')
}

# Load SSH keys from macOS Keychain once per ssh-agent session in the background
# https://apple.stackexchange.com/questions/48502/how-can-i-permanently-add-my-ssh-private-key-to-keychain-so-it-is-automatically
if [[ -o login && -S "$SSH_AUTH_SOCK" ]]; then
    _ssh_kc_stamp="${TMPDIR:-/tmp}/.ssh_keychain_loaded_${UID}_${SSH_AUTH_SOCK:h:t}"
    if [[ ! -f "$_ssh_kc_stamp" ]]; then
        touch "$_ssh_kc_stamp"
        { ssh-add --apple-load-keychain -q >/dev/null 2>&1 } &!
    fi
    unset _ssh_kc_stamp
fi

# direnv
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

# Android platform-tools
[[ -d "$HOME/android/platform-tools" ]] && export PATH="$HOME/android/platform-tools:$PATH"

# Colima Docker socket (alternatives: ~/.rd/bin for Rancher Desktop, ~/.docker/bin for Docker Desktop)
export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"

# Google Cloud SDK (the gcloud Oh My Zsh plugin already loads SDK path & completion)
if [[ -x "$HOME/.local/share/uv/python/cpython-3.12-macos-aarch64-none/bin/python3" ]]; then
    export CLOUDSDK_PYTHON="$HOME/.local/share/uv/python/cpython-3.12-macos-aarch64-none/bin/python3"
fi
export USE_GKE_GCLOUD_AUTH_PLUGIN=True

# IntelliJ IDEA CLI
[[ -d '/Applications/IntelliJ IDEA.app/Contents/MacOS' ]] && \
    export PATH='/Applications/IntelliJ IDEA.app/Contents/MacOS':$PATH

# Bash-style completions for tools that ship bash completers (AWS, Vault)
autoload -U +X bashcompinit && bashcompinit
[[ -x /usr/local/bin/aws_completer ]] && complete -C '/usr/local/bin/aws_completer' aws
[[ -x /opt/homebrew/bin/vault ]] && complete -o nospace -C /opt/homebrew/bin/vault vault

# GPG & default editor
export GPG_TTY=$(tty)
[[ -x /opt/homebrew/bin/nano ]] && export EDITOR=/opt/homebrew/bin/nano

# Build dependencies (zlib)
if [[ -d /opt/homebrew/opt/zlib ]]; then
    export LDFLAGS="-L/opt/homebrew/opt/zlib/lib"
    export CPPFLAGS="-I/opt/homebrew/opt/zlib/include"
    export PKG_CONFIG_PATH="/opt/homebrew/opt/zlib/lib/pkgconfig"
fi

# Java (set JAVA_HOME only when a JDK runtime is installed)
if _java_home=$(/usr/libexec/java_home 2>/dev/null); then
    export JAVA_HOME="$_java_home"
fi
unset _java_home

# Homebrew
export HOMEBREW_NO_AUTO_UPDATE=1

# Keep shell messages in English regardless of macOS regional format settings
export LANG=en_US.UTF-8
export LANGUAGE=en

# Atuin shell history
if (( $+commands[atuin] )); then
    export ATUIN_NOBIND="true"
    eval "$(atuin init zsh)"
    bindkey '^r' _atuin_search_widget
fi

# User local binaries
export PATH="$HOME/.local/bin:$PATH"
[[ -d "$HOME/.opencode/bin" ]] && export PATH="$HOME/.opencode/bin:$PATH"

# Machine- / work-specific overrides (untracked)
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"
