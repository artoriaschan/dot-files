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

# yazi shell wrapper
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}