# rg + fzf: search content and jump to the selected match.
function rf() {
  if ! command -v rg >/dev/null 2>&1; then
    echo "rf: rg is not installed" >&2
    return 1
  fi

  if ! command -v fzf >/dev/null 2>&1; then
    echo "rf: fzf is not installed" >&2
    return 1
  fi

  local query="${*:-}"
  if [[ -z "$query" ]]; then
    echo "Usage: rf <keyword>" >&2
    return 2
  fi

  local selected file line
  selected="$(
    rg --column --line-number --no-heading --color=always --smart-case -- "$query" |
      fzf --ansi \
        --delimiter ':' \
        --preview 'rg --color=always --context 3 --line-number --smart-case -- {q} {1}' \
        --preview-window 'right:60%:wrap' \
        --bind 'change:reload:rg --column --line-number --no-heading --color=always --smart-case -- {q} || true' \
        --query "$query"
  )" || return

  file="${selected%%:*}"
  line="${selected#*:}"
  line="${line%%:*}"

  if [[ -n "$file" && -n "$line" ]]; then
    "${EDITOR:-vim}" +"$line" -- "$file"
  fi
}

# ==============================================================================
# Yazi | 终端文件管理器
# ==============================================================================
# 使用方法:
#   yazi       打开文件管理器，退出后留在原目录
#   y          打开文件管理器，退出后自动 cd 到浏览的目录
# 常用键: j/k 上下移动, l 进入, h 返回, q 退出, 空格 选中, d 删除, r 重命名
# 注意: 函数中用 command cat 和 builtin cd 是为了避免被下面的 alias 干扰
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}
