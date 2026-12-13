#!/usr/bin/env bash
set -u

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../prompt.sh
source "$ROOT_DIR/prompt.sh"

short=$(shorten_dir "/srv/nginx/logs/2025/06/very-long-access-log-directory" 24)
if [[ "$short" != *"..."* ]]; then
  printf 'expected shortened path marker\n' >&2
  exit 1
fi
if (( ${#short} > 24 )); then
  printf 'shortened path exceeds limit\n' >&2
  exit 1
fi
printf 'long directory check passed\n'
