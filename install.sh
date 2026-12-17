#!/usr/bin/env bash
set -euo pipefail

OWNER="heysaad"
REPO="meetring-cue-releases"
APP_NAME="cue"

ARCH="$(uname -m)"
case "$ARCH" in
  arm64)  ARCH="arm64" ;;
  x86_64) ARCH="x86_64" ;;
  *) echo "error: unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

echo "==> Fetching latest release..."
LATEST=$(curl -fsSL "https://api.github.com/repos/${OWNER}/${REPO}/releases/latest" \
  -H "Accept: application/vnd.github.v3+json")
VERSION=$(echo "$LATEST" | jq -r '.tag_name | ltrimstr("v")')

DMG="cue.${VERSION}.${ARCH}.dmg"
DMG_URL="https://github.com/${OWNER}/${REPO}/releases/download/v${VERSION}/${DMG}"
SHA_URL="${DMG_URL}.sha256"

# Verify the asset exists
HTTP_CODE=$(curl -fsSL -o /dev/null -w "%{http_code}" "$DMG_URL")
if [ "$HTTP_CODE" != "200" ]; then
  echo "error: ${DMG} not found (HTTP ${HTTP_CODE})" >&2
  exit 1
fi

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "==> Downloading ${DMG}..."
curl -fSL -o "${TMPDIR}/${DMG}" "$DMG_URL"

echo "==> Verifying checksum..."
EXPECTED=$(curl -fSL "$SHA_URL" | awk '{print $1}')
ACTUAL=$(shasum -a 256 "${TMPDIR}/${DMG}" | awk '{print $1}')
if [ "$EXPECTED" != "$ACTUAL" ]; then
  echo "error: checksum mismatch (expected $EXPECTED, got $ACTUAL)" >&2
  exit 1
fi

echo "==> Mounting..."
MOUNT="${TMPDIR}/mnt"
hdiutil attach -nobrowse -readonly -quiet -mountpoint "$MOUNT" "${TMPDIR}/${DMG}" </dev/null
trap 'hdiutil detach -quiet "$MOUNT" 2>/dev/null || true; rm -rf "$TMPDIR"' EXIT

APP="$(find "$MOUNT" -maxdepth 1 -name '*.app' -type d | head -1)"
if [ -z "$APP" ]; then
  echo "error: no .app found in disk image" >&2
  exit 1
fi

echo "==> Installing to /Applications..."
if [ -d "/Applications/${APP_NAME}.app" ]; then
  echo "==> Removing old version..."
  rm -rf "/Applications/${APP_NAME}.app"
fi

cp -R "$APP" "/Applications/${APP_NAME}.app"
APP_DIR="/Applications/${APP_NAME}.app"

# Fix helper app names: Electron needs "Electron Helper.app", not "<AppName> Helper.app"
FRAMEWORKS="${APP_DIR}/Contents/Frameworks"
for helper in "$FRAMEWORKS"/*.app; do
  [ -d "$helper" ] || continue
  name=$(basename "$helper" .app)
  case "$name" in
    *" Helper"*)
      if [[ "$name" != "Electron Helper"* ]]; then
        new_name="Electron ${name#* }"
        mv "$helper" "${FRAMEWORKS}/${new_name}.app"
        macos="${FRAMEWORKS}/${new_name}.app/Contents/MacOS"
        mv "${macos}/${name}" "${macos}/${new_name}"
        /usr/libexec/PlistBuddy -c "Set :CFBundleExecutable ${new_name}" \
          "${FRAMEWORKS}/${new_name}.app/Contents/Info.plist"
      fi
      ;;
  esac
done
# Fix icon path: app expects build/icon.png
if [ -f "${APP_DIR}/Contents/Resources/icon.icns" ]; then
  mkdir -p "${APP_DIR}/Contents/Resources/build"
  sips -s format png "${APP_DIR}/Contents/Resources/icon.icns" \
    --out "${APP_DIR}/Contents/Resources/build/icon.png" >/dev/null 2>&1
fi

echo "==> Done! Installed ${APP_NAME} v${VERSION} to /Applications."
