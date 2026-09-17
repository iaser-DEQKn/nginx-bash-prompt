#!/usr/bin/env bash
set -u

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../prompt.sh
source "$ROOT_DIR/prompt.sh"

failures=0

check_contains() {
  local haystack="$1"
  local needle="$2"
  local label="$3"
  if [[ "$haystack" != *"$needle"* ]]; then
    printf 'FAIL: %s\n' "$label" >&2
    failures=$((failures + 1))
  fi
}

check_equals() {
  local actual="$1"
  local expected="$2"
  local label="$3"
  if [[ "$actual" != "$expected" ]]; then
    printf 'FAIL: %s (got %s, want %s)\n' "$label" "$actual" "$expected" >&2
    failures=$((failures + 1))
  fi
}

test_config_is_valid_toml() {
  python3 - "$ROOT_DIR/config/prompt.toml" <<'PY'
import pathlib
import sys
import tomllib
path = pathlib.Path(sys.argv[1])
tomllib.loads(path.read_text(encoding="utf-8"))
PY
}

test_config_values_are_read() {
  check_equals "$(toml_value layout time_format "$PROMPT_CONFIG")" "%H:%M:%S" "time format"
  check_equals "$(toml_value layout max_dir_chars "$PROMPT_CONFIG")" "48" "max dir chars"
}

test_prompt_contains_time_and_directory() {
  local ps1
  ps1=$(build_prompt "09:41:00" "/srv/nginx/logs")
  check_contains "$ps1" "[09:41:00]" "time segment"
  check_contains "$ps1" "/srv/nginx/logs" "directory segment"
  check_contains "$ps1" '\n' "prompt line break"
}

test_long_directory_is_shortened() {
  local short
  short=$(shorten_dir "/srv/nginx/logs/2025/06/very-long-access-log-directory" 24)
  check_contains "$short" "..." "shortened marker"
  if (( ${#short} > 24 )); then
    printf 'FAIL: shortened directory is too long\n' >&2
    failures=$((failures + 1))
  fi
}

test_home_directory_uses_tilde() {
  local short
  short=$(shorten_dir "$HOME/nginx/logs" 48)
  check_contains "$short" "~" "home marker"
}

test_config_is_valid_toml
test_config_values_are_read
test_prompt_contains_time_and_directory
test_long_directory_is_shortened
test_home_directory_uses_tilde

if (( failures > 0 )); then
  printf '%d test(s) failed\n' "$failures" >&2
  exit 1
fi

printf 'all prompt checks passed\n'
