#!/usr/bin/env bash
# Picks the right installer for this system. Pass options through (e.g. --dry-run).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
case "$(uname -s)" in
  Linux)  exec bash "$HERE/linux/install.sh" "$@" ;;
  MINGW*|MSYS*|CYGWIN*)
    echo "This looks like Windows. Run install.cmd (double-click) or, in PowerShell:" >&2
    echo "  powershell -ExecutionPolicy Bypass -File .\\install.ps1" >&2
    exit 1 ;;
  Darwin)
    echo "macOS is not covered by this kit. chiaki-ng has a Homebrew cask:" >&2
    echo "  brew install --cask streetpea/streetpea/chiaki-ng" >&2
    exit 1 ;;
  *) echo "Unsupported system: $(uname -s)" >&2; exit 1 ;;
esac
