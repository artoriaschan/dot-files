# ==============================================================================
# 别名
# ==============================================================================
# sfw
if command -v sfw >/dev/null 2>&1; then
  alias npm="sfw npm"
  alias pnpm="sfw pnpm"
  alias yarn="sfw yarn"
  alias bun="sfw bun"
  alias cargo="sfw cargo"
  alias uv="sfw uv"
fi

# eza | 替代 ls，支持彩色输出、文件图标、目录优先
# 使用方法: ls 普通列表, ll 详细列表, lt 树形视图
# alias ls="eza --icons --group-directories-first"
# alias ll="eza -l --icons --sort=name"
# alias lt="eza --tree --icons --level=2"

# lsd | 替代 ls，支持彩色输出、文件图标、目录优先
alias l='lsd -l'
alias la='lsd -a'
alias lla='lsd -la'
alias lt='lsd --tree'

# opencode
alias oc="opencode"
alias ocyolo=$'OPENCODE_PERMISSION=\'{"bash":{"*":"allow"},"edit":"allow","webfetch":"allow","external_directory":"allow","mcp":"allow","task":"allow","question":"allow","doom_loop":"allow"}\' opencode'

# bat | 替代 cat，支持语法高亮
# 使用方法: cat 文件名（实际调用 bat）
# 注意: --paging=never 禁用分页，--style=plain 去掉行号等装饰，只保留语法高亮
alias cat="bat --paging=never --style=plain"
