#!/usr/bin/env bash
# Refresh the self-contained Antigravity Marketplace plugin from the surface wrapper.
#
# The development surface uses a symlink into skills/. Antigravity Marketplace
# installs require a self-contained plugin directory with real files and README.md.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SOURCE="$REPO_ROOT/surfaces/antigravity/"
PLUGIN_ROOT="${1:-$REPO_ROOT/plugins}"
TARGET="$PLUGIN_ROOT/boltz-antigravity/"

mkdir -p "$TARGET"
rsync -acL --delete --delete-excluded \
  --exclude='.DS_Store' \
  --exclude='__pycache__' \
  --exclude='*.py[cod]' \
  --exclude='.gitkeep' \
  --exclude='DESIGN.md' \
  --exclude='GOTCHAS.md' \
  --exclude='GENERATED.md' \
  "$SOURCE" "$TARGET"

echo "Synced $TARGET"
