# Artorias 的 Dotfiles

个人 macOS 终端环境配置，核心目标是：启动安静、交互顺手、配置职责清晰。

当前主要包含 zsh、Ghostty、Starship、常用命令别名和小工具函数。

## 目录结构

```text
.
├── .config/
│   ├── ghostty/config      # Ghostty 终端配置
│   ├── starship.toml       # Starship 提示符配置
│   └── uv/uv.toml          # uv 镜像配置
├── .zsh/
│   ├── aliases.zsh         # 别名
│   └── functions.zsh       # 自定义函数
├── .zshenv                 # 所有 zsh 都会加载，只放 ZDOTDIR / XDG 变量
├── .zprofile               # 登录 shell 的 Homebrew、uv 等 PATH
├── .zshrc                  # 交互式 zsh 配置
└── README.md
```

## 依赖

| 工具 | 用途 |
| --- | --- |
| [Ghostty](https://ghostty.org) | GPU 加速终端模拟器 |
| [Starship](https://starship.rs) | 跨 shell 提示符 |
| [fzf](https://github.com/junegunn/fzf) | 模糊搜索历史、文件和搜索结果 |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | 智能目录跳转 |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | 高性能文本搜索，`rf` 函数依赖它 |
| [lsd](https://github.com/lsd-rs/lsd) | 彩色文件列表和树形目录 |
| [bat](https://github.com/sharkdp/bat) | 带语法高亮的 `cat` 替代品 |
| [yazi](https://github.com/sxyazi/yazi) | 终端文件管理器 |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | 历史命令自动建议 |
| [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | 命令行语法高亮 |
| [zsh-completions](https://github.com/zsh-users/zsh-completions) | 额外 Tab 补全 |
| [Bun](https://bun.sh) | JavaScript 运行时和包管理器 |
| [Maple Mono NF CN](https://github.com/subframe7536/maple-font) | 终端字体，含 Nerd Font 图标和中文支持 |

## 安装依赖

```bash
brew install --cask ghostty
brew install --cask font-maple-mono-nf
brew install starship fzf zoxide ripgrep lsd bat yazi zsh-autosuggestions zsh-syntax-highlighting zsh-completions
```

Bun 建议使用官方安装方式：

```bash
curl -fsSL https://bun.sh/install | bash
```

## 部署配置

建议使用符号链接，让仓库作为唯一配置源：

```bash
ln -sf "$PWD/.zshenv" "$HOME/.zshenv"
ln -sf "$PWD/.zprofile" "$HOME/.zprofile"
ln -sf "$PWD/.zshrc" "$HOME/.zshrc"
mkdir -p "$HOME/.zsh" "$HOME/.config/ghostty" "$HOME/.config"
ln -sf "$PWD/.zsh/aliases.zsh" "$HOME/.zsh/aliases.zsh"
ln -sf "$PWD/.zsh/functions.zsh" "$HOME/.zsh/functions.zsh"
ln -sf "$PWD/.config/starship.toml" "$HOME/.config/starship.toml"
mkdir -p "$HOME/.config/uv"
ln -sf "$PWD/.config/uv/uv.toml" "$HOME/.config/uv/uv.toml"
ln -sf "$PWD/.config/ghostty/config" "$HOME/.config/ghostty/config"
```

如果本机已有配置，先备份再链接：

```bash
cp "$HOME/.zshrc" "$HOME/.zshrc.bak"
cp "$HOME/.zshenv" "$HOME/.zshenv.bak"
cp "$HOME/.zprofile" "$HOME/.zprofile.bak"
```

## zsh 设计

zsh 配置按加载时机分层：

| 文件 | 加载时机 | 职责 |
| --- | --- | --- |
| `.zshenv` | 所有 zsh，包括脚本和非交互 shell | `ZDOTDIR`、XDG 变量 |
| `.zprofile` | 登录 shell | Homebrew、uv、Bun、Cargo 等登录 PATH |
| `.zshrc` | 交互式 shell | starship、nvm、alias、zoxide、fzf、completion |

`.zshenv` 保持极简，只放不会输出、不会交互、不会执行外部命令的全局变量：

```zsh
export ZDOTDIR="${ZDOTDIR:-$HOME}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
```

`.zprofile` 只放登录会话级配置，例如：

- Homebrew `shellenv`
- Homebrew 镜像地址
- uv PATH
- Bun、Cargo、opencode 这类命令路径

不要在 `.zprofile` 加载补全、prompt、alias、函数、键绑定或常用开发工具运行时。部分终端会启动非登录交互 shell，只放在 `.zprofile` 的交互工具可能不可用。

`.zshrc` 分成两层：

1. 非交互模式直接返回，避免 prompt、补全、bindkey 等交互逻辑影响脚本或 agent。
2. 非登录交互 shell 会补充加载 `.zprofile`，确保 IDE 终端和嵌套 zsh 也有登录 PATH。
3. 后续 prompt、补全、快捷键、插件只在交互终端启用。

`.zshrc` 内部顺序建议：

1. 历史记录和补全系统：`HISTFILE`、`compinit`。
2. Prompt 和导航工具：Starship、fzf、zoxide。
3. 运行时初始化：`nvm.sh` 这类会修改当前 shell 的运行时。
4. 运行时补全：Bun、nvm completion。
5. 本地模块：`.zsh/aliases.zsh`、`.zsh/functions.zsh`。
6. 快捷键：`bindkey`。
7. 语法高亮：`zsh-syntax-highlighting` 保持最后加载。

这可以避免脚本或工具执行 `source ~/.zshrc` 时出现 `starship`、`fzf`、`bindkey` 等交互插件报错。

可用下面命令验证：

```bash
zsh -n ~/.zshrc
zsh -fc 'source ~/.zshrc'
```

## Ghostty 配置

配置文件位于：

```text
~/.config/ghostty/config
```

当前重点设置：

| 配置 | 说明 |
| --- | --- |
| `font-family = "Maple Mono NF CN"` | 使用支持中文和 Nerd Font 图标的字体 |
| `theme = Ayu` | 终端主题 |
| `background-opacity = 0.90` | 背景透明度 |
| `background-blur-radius = 30` | macOS 背景模糊 |
| `cursor-style = block` | 默认块状光标 |
| `shell-integration = zsh` | 启用 zsh shell integration |
| `shell-integration-features = no-cursor` | 保留 shell integration，但禁止它把 prompt 光标改成细竖线 |
| `term = xterm-256color` | 兼容部分远程/root 环境 |

修改 Ghostty 配置后，可以按 `Cmd+Shift+,` 重新加载。部分配置只对新窗口生效，必要时重启 Ghostty。

## Starship 配置

`~/.config/starship.toml` 使用彩虹 powerline 风格，两行显示：

1. 第一行显示系统、用户、目录、Git、语言版本、Conda、时间和命令耗时。
2. 第二行显示输入符号。

如果图标显示异常，优先确认 Ghostty 字体是否为 `Maple Mono NF CN`，并确认字体已安装。

## 别名和函数

常用别名在 `.zsh/aliases.zsh`：

| 命令 | 说明 |
| --- | --- |
| `l` | `lsd -l` |
| `la` | `lsd -a` |
| `lla` | `lsd -la` |
| `lt` | `lsd --tree` |
| `cat` | `bat --paging=never --style=plain` |
| `oc` | `opencode` |

自定义函数在 `.zsh/functions.zsh`：

| 函数 | 说明 |
| --- | --- |
| `rf <keyword>` | 使用 `rg + fzf` 搜索内容并跳转到选中的文件行 |
| `y` | 打开 Yazi，退出后自动进入最后所在目录 |

## 常见问题

### Ghostty 设置了 block 光标，但还是细竖线

Ghostty 的 shell integration 默认会在 prompt 处把光标改成 `bar`。当前配置已通过下面这行禁用这个行为：

```ini
shell-integration-features = no-cursor
```

如果仍然是细竖线，确认配置是否已重新加载，或是否存在 macOS 额外配置覆盖：

```bash
ls -la "$HOME/Library/Application Support/com.mitchellh.ghostty"
```

### 非交互 source `.zshrc` 报错

确认 `.zshrc` 顶部有非交互早退：

```zsh
[[ $- != *i* ]] && return 0
```

脚本场景更推荐使用登录 shell 获取 `.zprofile` 中的 PATH，例如 `zsh -lc 'command'`，不要加载完整交互配置。

### `rf` 不能使用

确认安装了 `ripgrep` 和 `fzf`：

```bash
command -v rg
command -v fzf
```

### `cat` 行为变了

这里把 `cat` alias 到了 `bat`。如果脚本需要原始 `cat`，使用：

```bash
command cat file.txt
```

## 维护建议

- 所有 zsh 都必须知道的目录变量放进 `.zshenv`，并保持无输出、无交互、不执行外部命令。
- 登录前置设置、包管理器初始化和开发工具 PATH 放进 `.zprofile`。
- prompt、补全、快捷键、插件只放在 `.zshrc` 的交互区。
- 新增命令别名放进 `.zsh/aliases.zsh`。
- 新增可复用 shell 函数放进 `.zsh/functions.zsh`。
- 更新 Ghostty 后，用 `ghostty +show-config --default --docs` 查看最新配置项。
