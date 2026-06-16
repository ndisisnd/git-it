#!/bin/bash
set -e

# git-it skill installer via cURL
# Usage: curl -fsSL https://raw.githubusercontent.com/ndisisnd/git-it/main/install.sh | bash
# Or: bash install-curl.sh <repo-url>

REPO_URL="${1:-https://github.com/ndisisnd/git-it}"
INSTALL_DIR="${2:-$HOME/.claude/skills/git-it}"
RAW_GITHUB_URL="https://raw.githubusercontent.com/ndisisnd/git-it/main"

echo "Installing git-it skill from $REPO_URL..."

# Check dependencies
check_command() {
  if ! command -v "$1" &> /dev/null; then
    echo "❌ Error: $1 is not installed"
    exit 1
  fi
  echo "✓ $1 installed"
}

echo ""
echo "Checking dependencies..."
check_command "git"
check_command "gh"
check_command "curl"

# Create install directory
echo ""
echo "Creating installation directory: $INSTALL_DIR"
mkdir -p "$INSTALL_DIR/protocols"

# Download skill files
echo ""
echo "Downloading skill files..."

files=(
  "SKILL.md"
  "CHANGELOG.md"
  "protocols/protocol-reconcile-pr.md"
  "protocols/protocol-gate-and-merge.md"
  "protocols/protocol-gate-and-cleanup-branch.md"
)

for file in "${files[@]}"; do
  echo "  Downloading $file..."
  curl -fsSL "$RAW_GITHUB_URL/$file" -o "$INSTALL_DIR/$file" || {
    echo "❌ Failed to download $file"
    exit 1
  }
done

# Download install script for verification
echo "  Downloading install.sh..."
curl -fsSL "$RAW_GITHUB_URL/install.sh" -o "$INSTALL_DIR/install.sh"
chmod +x "$INSTALL_DIR/install.sh"

# Verify installation
echo ""
echo "Verifying installation..."
cd "$INSTALL_DIR"
bash install.sh

echo ""
echo "✅ git-it installed to: $INSTALL_DIR"
echo ""
echo "Next steps:"
echo "  1. Add to your Claude Code configuration"
echo "  2. Run: /git-it (or natural language like 'ship this branch')"
