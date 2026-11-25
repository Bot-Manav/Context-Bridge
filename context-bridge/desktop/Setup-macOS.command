#!/bin/bash
set -euo pipefail

BUILD_INSTALLER=0
if [[ "${1:-}" == "--build-installer" ]]; then BUILD_INSTALLER=1; fi
SOURCE_ROOT="$(cd "$(dirname "$0")" && pwd)"
INSTALL_ROOT="$HOME/Applications/Context Bridge"
SUPPORT_ROOT="$HOME/Library/Application Support/Context Bridge"
RUNTIME_ROOT="$SUPPORT_ROOT/runtime"

step() { printf '\n\033[1;36m==> %s\033[0m\n' "$1"; }
fail() { printf '\nSetup failed: %s\n' "$1"; read -r -p 'Press Return to close...' _; exit 1; }

printf '\033[1;32mContext Bridge Desktop setup (macOS)\033[0m\n'
printf 'This installs a private Node.js 22 runtime and app dependencies for your macOS user.\n'
printf 'It does not require administrator rights and does not delete saved Context Bridge data.\n'

step 'Preparing the application folder'
mkdir -p "$INSTALL_ROOT" "$RUNTIME_ROOT"
# Copy the app source but not build outputs or installed dependencies.
/usr/bin/ditto --rsrc --extattr "$SOURCE_ROOT" "$INSTALL_ROOT" 2>/dev/null || true
rm -rf "$INSTALL_ROOT/node_modules" "$INSTALL_ROOT/release"

step 'Checking the private Node.js runtime'
ARCH="$(uname -m)"
case "$ARCH" in
  arm64) NODE_ARCH='arm64' ;;
  x86_64) NODE_ARCH='x64' ;;
  *) fail "Unsupported Mac architecture: $ARCH" ;;
esac
NODE_HOME="$(find "$RUNTIME_ROOT" -maxdepth 1 -type d -name 'node-v22.*-darwin-*' -print 2>/dev/null | head -n 1 || true)"
if [[ -n "$NODE_HOME" && -x "$NODE_HOME/bin/node" ]]; then
  NODE_VER="$("$NODE_HOME/bin/node" -p 'process.versions.node')"
else
  NODE_VER=''
fi
if [[ -z "$NODE_VER" ]] || ! /usr/bin/awk -v v="$NODE_VER" 'BEGIN { split(v,a,"."); exit !((a[1]>22) || (a[1]==22 && (a[2]>12 || (a[2]==12 && a[3]>=0)))) }'; then
  step 'Downloading Node.js 22 from nodejs.org'
  NODE_VERSION="$(/usr/bin/curl -fsSL https://nodejs.org/dist/index.tab | /usr/bin/awk 'NR>1 && $1 ~ /^v22\./ {print $1; exit}')"
  [[ -n "$NODE_VERSION" ]] || fail 'Could not find a Node.js 22 release on nodejs.org.'
  ARCHIVE="node-${NODE_VERSION}-darwin-${NODE_ARCH}.tar.gz"
  TMP_ARCHIVE="${TMPDIR:-/tmp}/$ARCHIVE"
  /usr/bin/curl -fL --retry 3 "https://nodejs.org/dist/${NODE_VERSION}/${ARCHIVE}" -o "$TMP_ARCHIVE" || fail 'Could not download Node.js. Check your internet connection.'
  /usr/bin/tar -xzf "$TMP_ARCHIVE" -C "$RUNTIME_ROOT" || fail 'Could not extract Node.js.'
  NODE_HOME="$RUNTIME_ROOT/node-${NODE_VERSION}-darwin-${NODE_ARCH}"
fi
[[ -x "$NODE_HOME/bin/node" && -x "$NODE_HOME/bin/npm" ]] || fail 'Node.js runtime files are missing.'
ln -sfn "$NODE_HOME" "$SUPPORT_ROOT/node-runtime"
export PATH="$NODE_HOME/bin:$PATH"
ACTUAL_NODE="$(node -p 'process.versions.node')"
printf 'Using Node.js %s (%s)\n' "$ACTUAL_NODE" "$NODE_ARCH"

step 'Installing application dependencies (requires internet)'
cd "$INSTALL_ROOT"
npm install --no-audit --no-fund || fail 'npm dependency installation failed.'

if [[ "$BUILD_INSTALLER" -eq 1 ]]; then
  step 'Building the macOS DMG and ZIP'
  npm run build:mac || fail 'macOS packaging failed.'
  printf '\nBuild complete. Files are in: %s/release\n' "$INSTALL_ROOT"
  read -r -p 'Press Return to close...' _
  exit 0
fi

step 'Creating the app launcher'
LAUNCHER="$HOME/Applications/Context Bridge.command"
cat > "$LAUNCHER" <<'LAUNCH'
#!/bin/bash
set -e
APP_DIR="$HOME/Applications/Context Bridge"
RUNTIME_DIR="$HOME/Library/Application Support/Context Bridge/node-runtime/bin"
export PATH="$RUNTIME_DIR:$PATH"
cd "$APP_DIR"
exec "$APP_DIR/node_modules/.bin/electron" "$APP_DIR"
LAUNCH
chmod +x "$LAUNCHER"

printf '\nSetup complete. The launcher is at: %s\n' "$LAUNCHER"
printf 'Launching Context Bridge now. Close the app normally when finished.\n'
cd "$INSTALL_ROOT"
npm start
