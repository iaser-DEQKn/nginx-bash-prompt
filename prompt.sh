#!/usr/bin/env bash

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=lib/format.sh
source "$SCRIPT_DIR/lib/format.sh"

PROMPT_CONFIG="${PROMPT_CONFIG:-$SCRIPT_DIR/config/prompt.toml}"
TIME_FORMAT="%H:%M:%S"
LINE1_PREFIX="┌─"
LINE2_PREFIX="└─"
SEPARATOR=" "
MAX_DIR_CHARS=48
TIME_COLOR="36"
DIR_COLOR="32"

load_config() {
  local value
  if value=$(toml_value layout time_format "$PROMPT_CONFIG" 2>/dev/null); then
    TIME_FORMAT="$value"
  fi
  if value=$(toml_value layout line1_prefix "$PROMPT_CONFIG" 2>/dev/null); then
    LINE1_PREFIX="$value"
  fi
  if value=$(toml_value layout line2_prefix "$PROMPT_CONFIG" 2>/dev/null); then
    LINE2_PREFIX="$value"
  fi
  if value=$(toml_value layout separator "$PROMPT_CONFIG" 2>/dev/null); then
    SEPARATOR="$value"
  fi
  if value=$(toml_value layout max_dir_chars "$PROMPT_CONFIG" 2>/dev/null); then
    MAX_DIR_CHARS="$value"
  fi
  if value=$(toml_value colors time "$PROMPT_CONFIG" 2>/dev/null); then
    TIME_COLOR="$value"
  fi
  if value=$(toml_value colors directory "$PROMPT_CONFIG" 2>/dev/null); then
    DIR_COLOR="$value"
  fi
}

build_prompt() {
  local now="$1"
  local dir="$2"
  local short_dir
  short_dir=$(shorten_dir "$dir" "$MAX_DIR_CHARS")
  printf '\\[\\e[%sm\\]%s\\[\\e[0m\\][%s]\\n\\[\\e[%sm\\]%s\\[\\e[0m\\][%s]%s\\$ ' "$TIME_COLOR" "$LINE1_PREFIX" "$now" "$DIR_COLOR" "$LINE2_PREFIX" "$short_dir" "$SEPARATOR"
}

render_preview() {
  local now="$1"
  local dir="$2"
  local short_dir
  short_dir=$(shorten_dir "$dir" "$MAX_DIR_CHARS")
  printf '%s[%s]\n%s[%s]%s$ ' "$LINE1_PREFIX" "$now" "$LINE2_PREFIX" "$short_dir" "$SEPARATOR"
}

prompt_command() {
  local now
  now=$(date +"$TIME_FORMAT")
  PS1=$(build_prompt "$now" "$PWD")
}

main() {
  case "${1:-}" in
    --demo)
      load_config
      render_preview "$(date +"$TIME_FORMAT")" "$PWD"
      printf '\n'
      ;;
    --check)
      load_config
      printf 'config: %s\n' "$PROMPT_CONFIG"
      printf 'time format: %s\n' "$TIME_FORMAT"
      ;;
    *)
      printf 'Usage: source %s\n' "${BASH_SOURCE[0]}"
      printf '       %s --demo\n' "${BASH_SOURCE[0]}"
      ;;
  esac
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
else
  load_config
  PROMPT_COMMAND=prompt_command
  prompt_command
fi
