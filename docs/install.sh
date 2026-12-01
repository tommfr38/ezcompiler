#!/usr/bin/env bash
# ezc installer: curl -fsSL https://tommfr38.com/ezcompiler/install.sh | bash
set -euo pipefail

URL="${EZC_URL:-https://raw.githubusercontent.com/tommfr38/ezcompiler/main/ezc}"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "ezc only supports macOS." >&2
  exit 1
fi
# macOS ships a python3 stub that exists even without Command Line Tools, so actually run it
if ! python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 8) else 1)' >/dev/null 2>&1; then
  echo "ezc needs Python 3.8 or newer, and python3 isn't usable here." >&2
  echo "Install it with: xcode-select --install   (or: brew install python)" >&2
  exit 1
fi

dest=""
set -- /opt/homebrew/bin /usr/local/bin "$HOME/.local/bin"
[ -n "${EZC_BIN_DIR:-}" ] && set -- "$EZC_BIN_DIR"
for d in "$@"; do
  if [ "$d" = "$HOME/.local/bin" ] || [ -n "${EZC_BIN_DIR:-}" ]; then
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
if ! curl -fsSL "$URL" -o "$tmp"; then
  echo "Download failed. Check your internet connection and try again." >&2
  exit 1
fi
if ! head -n 1 "$tmp" | grep -q '^#!.*python'; then
  echo "Downloaded file doesn't look like ezc (got a web page instead?). Try again later." >&2
  exit 1
fi
chmod 755 "$tmp"
mv "$tmp" "$dest/ezc"
trap - EXIT

echo "Installed ezc to $dest/ezc"
case ":$PATH:" in
  *":$dest:"*) ;;
  *)
    # make it work in new terminals without the user having to edit anything
    line="export PATH=\"$dest:\$PATH\""
    for rc in "$HOME/.zshrc" "$HOME/.bash_profile"; do
      if [ "$rc" = "$HOME/.zshrc" ] || [ -f "$rc" ]; then
        grep -qsF "$line" "$rc" || printf '\n# added by ezc\n%s\n' "$line" >> "$rc"
      fi
    done
    echo "$dest wasn't on your PATH, so I added it to ~/.zshrc."
    echo "Open a new Terminal window (or run: source ~/.zshrc), then run: ezc"
    echo "Right now you can also run it directly: $dest/ezc"
    exit 0
    ;;
esac
echo "Run 'ezc' inside any source folder to get started."
