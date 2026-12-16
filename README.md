# zsh-setup

Fast, portable macOS `zsh` configuration built on [Oh My Zsh](https://ohmyz.sh/) with a custom `half-life-fpopic` theme (dynamic Python virtualenv, `mtime`-cached pure-`zsh` Kubernetes `(context:namespace)` indicator, and Git status).

## Prerequisites

- [iTerm2](https://iterm2.com/) (with optional Shell Integration)
- [Homebrew](https://brew.sh/)
- [Oh My Zsh](https://ohmyz.sh/#install)
- CLI tools via Homebrew:
  ```shell
  brew install uv direnv atuin nano gnu-getopt
  ```

## Setup

1. **Install Oh My Zsh**
   ```shell
   sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
   ```

2. **Install custom Oh My Zsh plugins**
   ```shell
   git clone https://github.com/zsh-users/zsh-autosuggestions "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
   git clone https://github.com/zsh-users/zsh-history-substring-search "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-history-substring-search"
   git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
   git clone https://github.com/tom-auger/cmdtime "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/cmdtime"
   ```
   > Note: Keep `zsh-syntax-highlighting` last in the `plugins=(...)` list in `.zshrc`.

3. **Copy (or symlink) dotfiles & custom theme**
   ```shell
   cp .zshenv .zprofile .zshrc "$HOME/"
   mkdir -p "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes"
   cp .oh-my-zsh/custom/themes/half-life-fpopic.zsh-theme "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/"
   ```

4. **Local / work-specific overrides (untracked)**
   Put company- or machine-specific exports, paths, and Keychain helpers in `~/.zprofile.local` and `~/.zshrc.local`. Both are sourced automatically if present and never committed to this repo.

5. **Reload shell**
   ```shell
   exec zsh -l
   ```

## References

- [Making a custom zsh theme](https://www.linkedin.com/pulse/making-custom-zsh-theme-fun-aesthetic-md-mohibur-rahman/)
- [Oh My Zsh built-in plugins](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins)
- [Migrate from fish to zsh](https://jonas.verhoelen.de/productivity/migrate-fish-to-zsh/)
