#!/bin/bash
set -e
cd "$(dirname "$0")"
if ! command -v node >/dev/null 2>&1; then
  echo "Node.js 22.12 or newer is required."
  read -r -p "Press Enter to close..."
  exit 1
fi
npm install
npm run build:mac
echo "Build complete. Check the release folder."
read -r -p "Press Enter to close..."
