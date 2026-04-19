#!/usr/bin/env bash
set -e

REPO="Tanendra77/solace-semp-mcp"
BRANCH="main"
INSTALL_DIR="${CLAUDE_PLUGIN_INSTALL_DIR:-$HOME/.claude-plugins/solace-semp-mcp}"
TMP_DIR=$(mktemp -d)

cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

echo "Installing solace-semp-mcp Claude Code plugin..."

# Check for required tools
if ! command -v curl &>/dev/null; then
  echo "Error: curl is required but not installed." >&2
  exit 1
fi
if ! command -v unzip &>/dev/null; then
  echo "Error: unzip is required but not installed." >&2
  exit 1
fi

# Download repo zip (no git required)
echo "Downloading from GitHub..."
curl -fsSL "https://github.com/$REPO/archive/refs/heads/$BRANCH.zip" -o "$TMP_DIR/repo.zip"

# Extract and copy only the plugin folder
unzip -q "$TMP_DIR/repo.zip" -d "$TMP_DIR/extracted"

mkdir -p "$INSTALL_DIR"
cp -r "$TMP_DIR/extracted/solace-semp-mcp-$BRANCH/plugin/." "$INSTALL_DIR/"

echo ""
echo "Plugin installed to: $INSTALL_DIR"
echo ""
echo "To use it in a session:"
echo "  cc --plugin-dir \"$INSTALL_DIR\""
echo ""
echo "To load it permanently, add this to your Claude Code settings (~/.claude/settings.json):"
echo "  {"
echo "    \"plugins\": [{ \"path\": \"$INSTALL_DIR\" }]"
echo "  }"
