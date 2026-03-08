#!/usr/bin/env bash
set -euo pipefail

: "${DEVICE_NAME:?DEVICE_NAME is required}"
: "${FIRMWARE_TYPE:?FIRMWARE_TYPE is required}"
: "${FIRMWARE_VERSION:?FIRMWARE_VERSION is required}"
: "${TTY_DEVICE:?TTY_DEVICE is required}"

if [[ "$DEVICE_NAME" != "ZBT-2" ]]; then
    echo "Error: Unsupported device '$DEVICE_NAME'. Only ZBT-2 is supported." >&2
    exit 1
fi

if [[ "$FIRMWARE_TYPE" != "zigbee" && "$FIRMWARE_TYPE" != "thread" ]]; then
    echo "Error: FIRMWARE_TYPE must be 'zigbee' or 'thread', got '$FIRMWARE_TYPE'." >&2
    exit 1
fi

REPO="NabuCasa/silabs-firmware-builder"
DOWNLOAD_DIR="/data/firmware/${DEVICE_NAME}/${FIRMWARE_TYPE}_${FIRMWARE_VERSION}"

# Determine the asset name pattern based on firmware type
if [[ "$FIRMWARE_TYPE" == "zigbee" ]]; then
    ASSET_PATTERN="zbt2_zigbee_ncp_"
elif [[ "$FIRMWARE_TYPE" == "thread" ]]; then
    ASSET_PATTERN="zbt2_openthread_rcp_"
fi

# Check if firmware already exists locally
EXISTING_FILE=""
if [[ -d "$DOWNLOAD_DIR" ]]; then
    EXISTING_FILE=$(find "$DOWNLOAD_DIR" -name "${ASSET_PATTERN}*.gbl" -print -quit 2>/dev/null || true)
fi

if [[ -n "$EXISTING_FILE" ]]; then
    echo "Firmware already downloaded: $EXISTING_FILE"
    FIRMWARE_FILE="$EXISTING_FILE"
else
    echo "Looking up release ${FIRMWARE_VERSION} from ${REPO}..."

    # Fetch release assets from GitHub API
    ASSETS_JSON=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/tags/${FIRMWARE_VERSION}")

    # Find the matching asset
    ASSET_NAME=$(echo "$ASSETS_JSON" | jq -r --arg pattern "$ASSET_PATTERN" \
        '.assets[].name | select(startswith($pattern) and endswith(".gbl"))')

    if [[ -z "$ASSET_NAME" ]]; then
        echo "Error: No firmware asset matching '${ASSET_PATTERN}*.gbl' found in release ${FIRMWARE_VERSION}." >&2
        exit 1
    fi

    DOWNLOAD_URL=$(echo "$ASSETS_JSON" | jq -r --arg name "$ASSET_NAME" \
        '.assets[] | select(.name == $name) | .browser_download_url')

    echo "Found firmware: $ASSET_NAME"
    echo "Downloading to ${DOWNLOAD_DIR}/${ASSET_NAME}..."

    mkdir -p "$DOWNLOAD_DIR"
    curl -fsSL -o "${DOWNLOAD_DIR}/${ASSET_NAME}" "$DOWNLOAD_URL"

    FIRMWARE_FILE="${DOWNLOAD_DIR}/${ASSET_NAME}"
    echo "Download complete."
fi

echo ""
echo "Probing device ${TTY_DEVICE}..."
universal-silabs-flasher --device "$TTY_DEVICE" probe

echo ""
echo "Flashing ${FIRMWARE_FILE} to ${TTY_DEVICE}..."
universal-silabs-flasher --device "$TTY_DEVICE" flash --firmware "$FIRMWARE_FILE" --profile zbt2

echo ""
echo "Verifying flash..."
universal-silabs-flasher --device "$TTY_DEVICE" probe

echo "Done."
