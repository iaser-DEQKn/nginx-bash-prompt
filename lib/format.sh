# shellcheck shell=bash

# Small helpers used by prompt.sh. Keep them free of side effects so tests
# can call them directly after sourcing prompt.sh.

toml_value() {
  local section="$1"
  local key="$2"
  local file="$3"
  local line value

  if [[ ! -r "$file" ]]; then
    return 1
  fi

  line=$(awk -v wanted="[$section]" -v key="$key" '
    $0 == wanted { inside = 1; next }
    /^\[/ { inside = 0 }
    inside && $0 ~ "^[[:space:]]*" key "[[:space:]]*=" { print; exit }
  ' "$file")

  if [[ -z "$line" ]]; then
    return 1
  fi

  value=${line#*=}
  value=${value%%#*}
  value=${value#"${value%%[![:space:]]*}"}
  value=${value%"${value##*[![:space:]]}"}
  value=${value#\"}
  value=${value%\"}
  printf '%s\n' "$value"
}

shorten_dir() {
  local dir="$1"
  local max="${2:-48}"
  local home="${HOME:-}"
  local base head keep

  if [[ -n "$home" && "$dir" == "$home"* ]]; then
    dir="~${dir#"$home"}"
  fi

  if (( ${#dir} <= max )); then
    printf '%s\n' "$dir"
    return 0
  fi

  if [[ "$dir" != */* ]]; then
    printf '...%s\n' "${dir: -$((max - 3))}"
    return 0
  fi

  base="${dir##*/}"
  head="${dir%/*}"

  if (( ${#base} + 4 >= max )); then
    printf '...%s\n' "${dir: -$((max - 3))}"
    return 0
  fi

  keep=$((max - ${#base} - 4))
  if (( keep < 1 )); then
    keep=1
  fi

  printf '%s/.../%s\n' "${head:0:keep}" "$base"
}
