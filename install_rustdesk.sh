#!/bin/bash

set -e

# =============================
# CONFIG
# =============================

APP_NAME="RustDesk.app"
APP_DEST="/Applications/${APP_NAME}"
TARGET_VER="1.4.4"

# URLs for each architecture
DMG_URL_ARM="https://github.com/rustdesk/rustdesk/releases/download/1.4.4/rustdesk-1.4.4-aarch64.dmg"
DMG_URL_INTEL="https://github.com/rustdesk/rustdesk/releases/download/1.4.4/rustdesk-1.4.4-x86_64.dmg"

DMG_PATH="/tmp/rustdesk.dmg"

# =============================
# 1) Detect architecture
# =============================

ARCH=$(/usr/bin/uname -m)
echo "Detected architecture: $ARCH"

case "$ARCH" in
  arm64)
    DMG_URL="$DMG_URL_ARM"
    ;;
  x86_64)
    DMG_URL="$DMG_URL_INTEL"
    ;;
  *)
    echo "Unsupported architecture: $ARCH"
    exit 1
    ;;
esac

# =============================
# 2) Check if RustDesk is already installed
# =============================

if [ -d "$APP_DEST" ]; then
  INSTALLED_VER=$(/usr/bin/defaults read "${APP_DEST}/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null || echo "0")
  echo "Found existing RustDesk version: $INSTALLED_VER"

  if [ "$INSTALLED_VER" = "$TARGET_VER" ]; then
    echo "RustDesk ${TARGET_VER} is already installed. Exiting."
    exit 0
  else
    echo "RustDesk ${INSTALLED_VER} installed, upgrading to ${TARGET_VER}..."
  fi
else
  echo "RustDesk is not installed. Proceeding with fresh install..."
fi

# =============================
# 3) Download DMG
# =============================

echo "Downloading RustDesk DMG from: $DMG_URL"
/usr/bin/curl -L -o "$DMG_PATH" "$DMG_URL"

if [ ! -f "$DMG_PATH" ]; then
  echo "Download failed, DMG not found at $DMG_PATH"
  exit 1
fi

# =============================
# 4) Mount DMG
# =============================

echo "Mounting DMG..."
MOUNT_OUTPUT=$(/usr/bin/hdiutil attach "$DMG_PATH" -nobrowse)
MOUNT_POINT=$(echo "$MOUNT_OUTPUT" | awk 'END {print $3}')

if [ -z "$MOUNT_POINT" ] || [ ! -d "$MOUNT_POINT" ]; then
  echo "Failed to mount DMG."
  /bin/rm -f "$DMG_PATH"
  exit 1
fi

echo "Mounted at: $MOUNT_POINT"
echo "Searching for ${APP_NAME} in mounted volume..."

SRC_APP=$(find "$MOUNT_POINT" -maxdepth 3 -type d -name "$APP_NAME" -print -quit)

if [ -z "$SRC_APP" ]; then
  echo "ERROR: ${APP_NAME} not found in mounted DMG."
  /usr/bin/hdiutil detach "$MOUNT_POINT" -quiet || true
  /bin/rm -f "$DMG_PATH"
  exit 1
fi

echo "Found app at: $SRC_APP"

# =============================
# 5) Remove existing app (if any) and copy new version
# =============================

if [ -d "$APP_DEST" ]; then
  echo "Removing existing ${APP_NAME}..."
  /bin/rm -rf "$APP_DEST"
fi

echo "Copying ${APP_NAME} to /Applications..."
/bin/cp -R "$SRC_APP" /Applications/

# Fix ownership (optional, but good practice)
echo "Fixing ownership..."
/usr/sbin/chown -R root:wheel "$APP_DEST" 2>/dev/null || true

# =============================
# 6) Clean up
# =============================

echo "Detaching DMG..."
/usr/bin/hdiutil detach "$MOUNT_POINT" -quiet || true

echo "Removing downloaded DMG..."
/bin/rm -f "$DMG_PATH"

echo "RustDesk ${TARGET_VER} installation completed successfully."
exit 0
