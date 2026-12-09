#!/usr/bin/env bash
# Package the Claude Code, Codex CLI, Antigravity, Gemini CLI, and MCPB plugin surfaces for release.
# Surface contents are staged through a dereferenced copy so published archives
# are self-contained and do not depend on repo-relative symlinks resolving after
# extraction.
#
# Usage: scripts/package-plugins.sh
#
# Produces:
#   dist/claude-code-cli-<version>.zip
#   dist/<codex-plugin-name>-<version>.zip
#   dist/boltz-antigravity-<version>.zip
#   dist/<gemini-extension-name>-<version>.zip
#   dist/boltz-mcpb-<version>.mcpb

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST="$REPO_ROOT/dist"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/boltz-package-plugins.XXXXXX")"

cleanup() {
  rm -rf "$TMP_ROOT"
}
trap cleanup EXIT

mkdir -p "$DIST"
find "$DIST" -maxdepth 1 -type f -name '*.zip' -delete
find "$DIST" -maxdepth 1 -type f -name '*.mcpb' -delete

copy_surface_tree() {
  local surface="$1" stage_dir="$2"
  rsync -aL \
    --exclude='.DS_Store' \
    --exclude='__pycache__' \
    --exclude='*.py[cod]' \
    --exclude='.gitkeep' \
    --exclude='README.md' \
    --exclude='DESIGN.md' \
    --exclude='GOTCHAS.md' \
    --exclude='GENERATED.md' \
    "$REPO_ROOT/surfaces/$surface/" "$stage_dir/"
}

zip_stage_dir() {
  local stage_dir="$1" out="$2"
  rm -f "$out"
  (cd "$stage_dir" && zip -qr "$out" .)
}

pack_cli_plugin() {
  local surface="$1" manifest_path="$2" output_name="${3:-$1}"
  local version
  version=$(jq -r .version "$REPO_ROOT/surfaces/$surface/$manifest_path")
  local out="$DIST/${output_name}-${version}.zip"
  local stage_dir="$TMP_ROOT/${surface}"

  echo "Packing $surface (v$version)..."
  mkdir -p "$stage_dir"
  copy_surface_tree "$surface" "$stage_dir"
  zip_stage_dir "$stage_dir" "$out"
  echo "  → $out"
}

pack_antigravity_plugin() {
  local source="$REPO_ROOT/surfaces/antigravity"
  local version out stage_dir
  version="$(jq -r .version "$source/plugin.json")"
  out="$DIST/boltz-antigravity-${version}.zip"
  stage_dir="$TMP_ROOT/boltz-antigravity"

  echo "Packing boltz-antigravity (v$version)..."
  mkdir -p "$stage_dir"
  rsync -aL \
    --exclude='.DS_Store' \
    --exclude='__pycache__' \
    --exclude='*.py[cod]' \
    --exclude='.gitkeep' \
    --exclude='DESIGN.md' \
    --exclude='GOTCHAS.md' \
    --exclude='GENERATED.md' \
    "$source/" "$stage_dir/"
  zip_stage_dir "$stage_dir" "$out"
  echo "  → $out"
}

pack_gemini_extension() {
  local source="$REPO_ROOT/surfaces/gemini-cli"
  local name version out stage_dir
  name="$(jq -r .name "$source/gemini-extension.json")"
  version="$(jq -r .version "$source/gemini-extension.json")"
  out="$DIST/${name}-${version}.zip"
  stage_dir="$TMP_ROOT/${name}"

  echo "Packing $name (v$version)..."
  mkdir -p "$stage_dir"
  rsync -aL \
    --exclude='.DS_Store' \
    --exclude='__pycache__' \
    --exclude='*.py[cod]' \
    "$source/" "$stage_dir/"
  zip_stage_dir "$stage_dir" "$out"
  echo "  → $out"
}

pack_mcpb_plugin() {
  local source="$REPO_ROOT/plugins/boltz-mcpb"
  local version
  version=$(jq -r .version "$source/manifest.json")
  local out="$DIST/boltz-mcpb-${version}.mcpb"
  local stage_dir="$TMP_ROOT/boltz-mcpb"

  echo "Packing boltz-mcpb (v$version)..."
  mkdir -p "$stage_dir"
  rsync -aL \
    --exclude='.DS_Store' \
    --exclude='node_modules' \
    --exclude='*.mcpb' \
    "$source/" "$stage_dir/"
  (cd "$stage_dir" && npm ci --omit=dev)
  (cd "$REPO_ROOT/surfaces/mcpb" && npx --yes @anthropic-ai/mcpb@2.1.2 validate "$stage_dir/manifest.json")
  (cd "$REPO_ROOT/surfaces/mcpb" && npx --yes @anthropic-ai/mcpb@2.1.2 pack "$stage_dir" "$out")
  echo "  → $out"
}

codex_plugin_name="$(jq -r .name "$REPO_ROOT/surfaces/codex-cli/.codex-plugin/plugin.json")"

pack_cli_plugin claude-code-cli ".claude-plugin/plugin.json"
pack_cli_plugin codex-cli       ".codex-plugin/plugin.json" "$codex_plugin_name"
pack_antigravity_plugin
pack_gemini_extension
pack_mcpb_plugin

echo
echo "Packaged surfaces:"
ls -lh "$DIST"/*.zip "$DIST"/*.mcpb
