# ==============================================================================
# Login shell environment
# ==============================================================================
# .zprofile is loaded for login zsh sessions. Keep it focused on login PATH and
# package-manager setup. Interactive behavior belongs in .zshrc.

# Homebrew
export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/brew.git"
export HOMEBREW_CORE_GIT_REMOTE="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/homebrew-core.git"
export HOMEBREW_API_DOMAIN="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles/api"
export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles"
export HOMEBREW_PIP_INDEX_URL="https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple"
export HOMEBREW_INSTALL_FROM_API=1

if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Development tool PATH
export UV_INSTALL_DIR="${UV_INSTALL_DIR:-$HOME/.local/bin}"
export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

typeset -U path PATH
path=(
    "$UV_INSTALL_DIR"
    "$BUN_INSTALL/bin"
    "$HOME/.opencode/bin"
    $path
)

[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
