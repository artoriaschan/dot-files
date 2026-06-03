# ==============================================================================
# 环境变量和 PATH
# ==============================================================================
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.bun/bin:$PATH"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# Claude Code
export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=true

# 非交互 shell 只需要环境变量，避免 prompt、补全、bindkey 等交互插件报错。
[[ $- != *i* ]] && return 0

# ==============================================================================
# 历史记录
# ==============================================================================
# zsh 历史命令配置，autosuggestions 和 fzf 都依赖历史记录
# HISTFILE: 历史记录文件路径
# HISTSIZE: 内存中保留的历史条数
# SAVEHIST: 写入文件的历史条数
# share_history: 多个终端窗口共享历史
# hist_ignore_all_dups: 有重复时只保留最新一条
# hist_ignore_space: 命令前加空格不记录（用于敏感命令）
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history
setopt share_history
setopt hist_ignore_all_dups
setopt hist_ignore_space

# ==============================================================================
# zsh-completions | 补全增强
# ==============================================================================
# 扩展 zsh 的 Tab 补全候选列表，支持更多命令的参数补全
# 使用方法: 输入命令后按 Tab 键
# 注意: fpath 必须在 compinit 之前，否则补全定义不会被扫描到
[[ -d /opt/homebrew/share/zsh-completions ]] && fpath=(/opt/homebrew/share/zsh-completions $fpath)
autoload -Uz compinit && compinit -u
# Tab 补全时显示候选菜单，连续按 Tab 可用光标在列表中移动选择
zstyle ':completion:*' menu select
# 补全大小写不敏感，输入 cd dow 可以补出 Downloads
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# ==============================================================================
# Starship | 终端提示符
# ==============================================================================
# 跨 shell 的提示符工具，显示当前目录、git 分支、语言版本等
# 配置文件: ~/.config/starship.toml（不创建则使用默认样式）
# 注意: 放在 compinit 之后，避免补全系统冲突
if command -v starship >/dev/null 2>&1 && [[ ${TERM:-} != dumb ]]; then
    eval "$(starship init zsh)"
fi

# ==============================================================================
# fzf | 模糊搜索
# ==============================================================================
# 交互式模糊搜索工具，为 zsh 注册快捷键和补全
# 使用方法:
#   Ctrl+R  模糊搜索历史命令
#   Ctrl+T  模糊搜索当前目录下的文件
#   命令 **<Tab>  触发 fzf 补全，如: cd **<Tab>、kill **<Tab>
if command -v fzf >/dev/null 2>&1 && [[ -t 0 && -t 1 ]]; then
    source <(fzf --zsh)
fi

# ==============================================================================
# zoxide | 智能目录跳转
# ==============================================================================
# 记录你访问过的目录，根据频率和时间智能匹配
# 使用方法:
#   z foo        跳转到路径包含 "foo" 的最常访问目录
#   z foo bar    匹配同时包含 "foo" 和 "bar" 的路径
#   zi foo       交互模式（配合 fzf 选择）
# 数据文件: ~/.local/share/zoxide/db.zo（自动衰减，无需清理）
# 注意: 不要设置 alias cd="z"，会导致 zoxide 无法正确记录访问
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi

# ==============================================================================
# zsh-autosuggestions | 自动建议
# ==============================================================================
# 根据历史命令在光标后显示灰色建议
# 使用方法: 输入时自动出现灰色提示，按 → 或 Ctrl+F 接受
# 注意: 依赖历史记录，上面的 HISTFILE 配置不能少
if [[ -r /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
    source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# ==============================================================================
# zsh-syntax-highlighting | 语法高亮
# ==============================================================================
# 命令输入时实时着色：存在的命令绿色，不存在的红色，字符串高亮等
# 注意: 官方要求必须是最后一个被 source 的插件，否则无法正确高亮其他插件的命令
if [[ -r /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
    source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# ==============================================================================
# 快捷键
# ==============================================================================
# Ctrl+F 接受 autosuggestions 的建议（默认是 → 键，Ctrl+F 更顺手）
if (( $+widgets[autosuggest-accept] )); then
    bindkey '^F' autosuggest-accept
fi

# bun completions
[[ -r "$HOME/.bun/_bun" ]] && source "$HOME/.bun/_bun"

[[ -f ~/.zsh/aliases.zsh ]] && source ~/.zsh/aliases.zsh
[[ -f ~/.zsh/functions.zsh ]] && source ~/.zsh/functions.zsh
