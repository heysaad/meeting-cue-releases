#!/usr/bin/env bash
set -euo pipefail

VERSION="0.1.0"
OWNER="heysaad"
REPO="meetring-cue-releases"
APP_NAME="cue"

ARCH="$(uname -m)"
case "$ARCH" in
  arm64)  ARCH="arm64" ;;
  x86_64) ARCH="x86_64" ;;
  *) echo "error: unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

DMG="cue.${VERSION}.${ARCH}.dmg"
DMG_URL="https://github.com/${OWNER}/${REPO}/releases/download/v${VERSION}/${DMG}"
SHA_URL="${DMG_URL}.sha256"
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

echo "==> Mounting DMG..."
MOUNT="$(hdiutil attach -nobrowse -plist "${TMPDIR}/${DMG}" 2>/dev/null | \
  xmllint --xpath 'string(/plist/dict/array/dict/key[text="mount-point"]/following-sibling::string[1])' - 2>/dev/null)"

if [ -z "$MOUNT" ]; then
  echo "error: failed to mount DMG" >&2
  exit 1
fi

# Find the .app inside the mounted DMG (could be at root or in a subfolder)
APP="$(find "$MOUNT" -maxdepth 2 -name '*.app' -type d | head -1)"
if [ -z "$APP" ]; then
  echo "error: no .app found in DMG" >&2
  hdiutil detach "$MOUNT" -quiet 2>/dev/null || true
  exit 1
fi

echo "==> Installing to /Applications..."
if [ -d "/Applications/${APP_NAME}.app" ]; then
  echo "==> Removing old version..."
  rm -rf "/Applications/${APP_NAME}.app"
fi

cp -R "$APP" /Applications/

echo "==> Unmounting DMG..."
hdiutil detach "$MOUNT" -quiet

echo "==> Done! Launch ${APP_NAME} from /Applications or Spotlight."
