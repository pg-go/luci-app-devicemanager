#!/bin/sh
# Device Manager installer: downloads the latest release packages
# (aarch64_cortex-a53) and installs them with apk or opkg.
set -e

REPO="pg-go/luci-app-devicemanager"
API="https://api.github.com/repos/${REPO}/releases/latest"
TMP_DIR="/tmp/devicemanager-install"
mkdir -p "$TMP_DIR"
cd "$TMP_DIR"

if command -v apk >/dev/null 2>&1; then
    EXT="apk"
elif command -v opkg >/dev/null 2>&1; then
    EXT="ipk"
else
    echo "No apk/opkg found, abort."
    exit 1
fi

echo "== Fetching latest release info..."
URLS=$(wget -qO- "$API" | grep -o "https://[^\"]*\.${EXT}" | grep -v tar.gz)
if [ -z "$URLS" ]; then
    echo "No .${EXT} assets in latest release, abort."
    exit 1
fi

for url in $URLS; do
    echo "== Downloading $url"
    wget -q "$url"
done

echo "== Installing..."
if [ "$EXT" = "apk" ]; then
    apk add --allow-untrusted ./*.apk
else
    opkg update
    opkg install ./*.ipk
fi

/etc/init.d/devicemanager enable
/etc/init.d/devicemanager restart
echo "== Done. Menu: Services -> Device Manager"
