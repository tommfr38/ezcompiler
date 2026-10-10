#!/usr/bin/env bash
# ezc installer: curl -fsSL https://tommfr38.com/ezcompiler/install.sh | bash
set -euo pipefail

URL="https://raw.githubusercontent.com/tommfr38/ezcompiler/main/ezc"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "ezc only supports macOS." >&2
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required but was not found. Install it with: xcode-select --install" >&2
  exit 1
fi

dest=""
for d in /opt/homebrew/bin /usr/local/bin "$HOME/.local/bin"; do
  if [ "$d" = "$HOME/.local/bin" ]; then
    mkdir -p "$d" 2>/dev/null || true
  fi
  if [ -d "$d" ] && [ -w "$d" ]; then
    dest="$d"
    break
  fi
done
if [ -z "$dest" ]; then
  echo "No writable install directory found." >&2
  exit 1
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
echo "Downloading ezc..."
curl -fsSL "$URL" -o "$tmp"
chmod +x "$tmp"
mv "$tmp" "$dest/ezc"
trap - EXIT

echo "Installed ezc to $dest/ezc"
case ":$PATH:" in
  *":$dest:"*) ;;
  *)
    echo "Note: $dest is not on your PATH. Add it with:"
    echo "  echo 'export PATH=\"$dest:\$PATH\"' >> ~/.zshrc && source ~/.zshrc"
    ;;
esac
echo "Run 'ezc' inside any source folder to get started."
