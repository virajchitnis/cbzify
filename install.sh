#!/usr/bin/env bash
#
# install.sh — install the `mkcbz`/`uncbz` commands and their Finder Quick Actions.
#
# Run:  ./install.sh
# Uninstall:  ./install.sh --uninstall

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICES_DIR="$HOME/Library/Services"
CANDIDATE_BINDIRS=(/usr/local/bin /opt/homebrew/bin "$HOME/.local/bin")

# Each tool: command name | Quick Action bundle | placeholder token in the .wflow
TOOLS=(
  "mkcbz|Make CBZ.workflow|__MKCBZ__"
  "uncbz|Extract CBZ.workflow|__UNCBZ__"
)

uninstall() {
  for entry in "${TOOLS[@]}"; do
    IFS='|' read -r cmd wf _ <<<"$entry"
    echo "Removing Quick Action: $SERVICES_DIR/$wf"
    rm -rf "$SERVICES_DIR/$wf"
    for d in "${CANDIDATE_BINDIRS[@]}"; do
      if [[ -L "$d/$cmd" ]]; then
        echo "Removing command: $d/$cmd"
        rm -f "$d/$cmd"
      fi
    done
  done
  /System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true
  echo "Uninstalled."
}

if [[ "${1:-}" == "--uninstall" ]]; then
  uninstall
  exit 0
fi

# Pick a writable PATH directory for the command symlinks.
bindir=""
for d in "${CANDIDATE_BINDIRS[@]}"; do
  if [[ -d "$d" && -w "$d" ]]; then bindir="$d"; break; fi
done
if [[ -z "$bindir" ]]; then
  bindir="$HOME/.local/bin"
  mkdir -p "$bindir"
fi

mkdir -p "$SERVICES_DIR"

for entry in "${TOOLS[@]}"; do
  IFS='|' read -r cmd wf token <<<"$entry"
  script_src="$REPO_DIR/$cmd"

  # 1. Terminal command (symlink to the canonical script in this repo).
  chmod +x "$script_src"
  ln -sf "$script_src" "$bindir/$cmd"
  echo "Installed command: $bindir/$cmd -> $script_src"

  # 2. Finder Quick Action.
  wf_dst="$SERVICES_DIR/$wf"
  rm -rf "$wf_dst"
  cp -R "$REPO_DIR/$wf" "$wf_dst"

  # Inject the absolute script path into the workflow's shell command.
  wflow="$wf_dst/Contents/document.wflow"
  /usr/bin/sed -i '' "s|$token|${script_src//|/\\|}|g" "$wflow"

  if ! /usr/bin/plutil -lint "$wflow" >/dev/null; then
    echo "ERROR: generated workflow plist is invalid: $wflow" >&2
    exit 1
  fi
  echo "Installed Quick Action: $wf_dst"
done

# Register the new services so they appear in Finder immediately.
/System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true

case ":$PATH:" in
  *":$bindir:"*) ;;
  *) echo
     echo "NOTE: $bindir is not on your PATH. Add this to ~/.zshrc:"
     echo "      export PATH=\"$bindir:\$PATH\"" ;;
esac

cat <<EOF

Done. Usage:
  • Make:    mkcbz <file-or-folder> [more ...]   (right-click -> Quick Actions -> Make CBZ)
  • Extract: uncbz <file.cbz> [more ...]         (right-click -> Quick Actions -> Extract CBZ)

If a Quick Action doesn't appear yet, enable it in
System Settings -> Keyboard -> Keyboard Shortcuts -> Services -> Files and Folders.
EOF
