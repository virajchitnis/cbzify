#!/usr/bin/env bash
#
# install.sh — install the `mkcbz` command and the "Make CBZ" Finder Quick Action.
#
# Run:  ./install.sh
# Uninstall:  ./install.sh --uninstall

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_SRC="$REPO_DIR/mkcbz"
WORKFLOW_SRC="$REPO_DIR/Make CBZ.workflow"
SERVICES_DIR="$HOME/Library/Services"
WORKFLOW_DST="$SERVICES_DIR/Make CBZ.workflow"

# Where the installed mkcbz lives (must be a stable absolute path for the Quick Action).
INSTALL_BIN="$REPO_DIR/mkcbz"   # the command is symlinked to this canonical script

uninstall() {
  echo "Removing Quick Action: $WORKFLOW_DST"
  rm -rf "$WORKFLOW_DST"
  for d in /usr/local/bin /opt/homebrew/bin "$HOME/.local/bin"; do
    if [[ -L "$d/mkcbz" ]]; then
      echo "Removing command: $d/mkcbz"
      rm -f "$d/mkcbz"
    fi
  done
  /System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true
  echo "Uninstalled."
}

if [[ "${1:-}" == "--uninstall" ]]; then
  uninstall
  exit 0
fi

chmod +x "$SCRIPT_SRC"

# --- 1. Install the terminal command (symlink into a PATH directory) ---------
bindir=""
for d in /usr/local/bin /opt/homebrew/bin "$HOME/.local/bin"; do
  if [[ -d "$d" && -w "$d" ]]; then bindir="$d"; break; fi
done
if [[ -z "$bindir" ]]; then
  bindir="$HOME/.local/bin"
  mkdir -p "$bindir"
fi

ln -sf "$SCRIPT_SRC" "$bindir/mkcbz"
echo "Installed command: $bindir/mkcbz -> $SCRIPT_SRC"
case ":$PATH:" in
  *":$bindir:"*) ;;
  *) echo "NOTE: $bindir is not on your PATH. Add this to ~/.zshrc:"
     echo "      export PATH=\"$bindir:\$PATH\"" ;;
esac

# --- 2. Install the Finder Quick Action --------------------------------------
mkdir -p "$SERVICES_DIR"
rm -rf "$WORKFLOW_DST"
cp -R "$WORKFLOW_SRC" "$WORKFLOW_DST"

# Inject the absolute mkcbz path into the workflow's shell command.
wflow="$WORKFLOW_DST/Contents/document.wflow"
/usr/bin/sed -i '' "s|__MKCBZ__|${INSTALL_BIN//|/\\|}|g" "$wflow"

# Validate the edited plist.
if ! /usr/bin/plutil -lint "$wflow" >/dev/null; then
  echo "ERROR: generated workflow plist is invalid." >&2
  exit 1
fi

# Register the new service so it appears in Finder immediately.
/System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true

echo "Installed Quick Action: $WORKFLOW_DST"
echo
echo "Done. Usage:"
echo "  • Terminal: mkcbz <file-or-folder> [more ...]"
echo "  • Finder:   right-click an image or folder -> Quick Actions -> Make CBZ"
echo
echo "If 'Make CBZ' doesn't appear yet, enable it in"
echo "System Settings -> Keyboard -> Keyboard Shortcuts -> Services -> Files and Folders."
