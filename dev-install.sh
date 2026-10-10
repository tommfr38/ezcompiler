#!/bin/bash
# symlinks ezc into a writable PATH directory
here="$(cd "$(dirname "$0")" && pwd)"
for d in /opt/homebrew/bin /usr/local/bin "$HOME/.local/bin"; do
  mkdir -p "$d" 2>/dev/null
  if [ -w "$d" ]; then ln -sf "$here/ezc" "$d/ezc" && echo "Installed: $d/ezc" && exit 0; fi
done
echo "No writable bin dir found; add $here to your PATH." >&2; exit 1
