#!/bin/bash

# Installs ampersand_flutter command globally by creating a symlink

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SCAFFOLD_PATH="$SCRIPT_DIR/scaffold.sh"
SYMLINK_PATH="/usr/local/bin/ampersand_flutter"

if [ -L "$SYMLINK_PATH" ] || [ -e "$SYMLINK_PATH" ]; then
  echo "Updating existing symlink at $SYMLINK_PATH"
  sudo rm "$SYMLINK_PATH"
fi

sudo ln -s "$SCAFFOLD_PATH" "$SYMLINK_PATH"

echo "Installed! You can now run:"
echo "  ampersand_flutter <project_name>"
echo ""
echo "Example:"
echo "  ampersand_flutter my_app"
