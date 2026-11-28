#!/bin/sh
set -eu

command -v pi >/dev/null || { printf '%s\n' 'Install Pi first: https://pi.dev/' >&2; exit 1; }

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
while read -r source || [ -n "$source" ]; do
  case "$source" in
    ''|\#*) continue ;;
  esac
  pi install "$source" </dev/null
done < "$here/plugins.txt"
