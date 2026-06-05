# ==============================================================================
# Global zsh environment
# ==============================================================================
# Loaded by every zsh process. Keep this file silent and cheap: no command
# output, no prompt setup, no completions, and no interactive runtime init.

export ZDOTDIR="${ZDOTDIR:-$HOME}"

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
