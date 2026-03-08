# Nabu Casa Updater

Docker image for flashing Silicon Labs firmware to Nabu Casa devices using [universal-silabs-flasher](https://github.com/NabuCasa/universal-silabs-flasher).

Firmware binaries are downloaded from [NabuCasa/silabs-firmware-builder](https://github.com/NabuCasa/silabs-firmware-builder) releases and cached locally to avoid re-downloading.

## Supported Devices

- ZBT-2

## Environment Variables

| Variable | Description | Example |
|---|---|---|
| `DEVICE_NAME` | Device model (must be `ZBT-2`) | `ZBT-2` |
| `FIRMWARE_TYPE` | `zigbee` or `thread` | `zigbee` |
| `FIRMWARE_VERSION` | Release tag from silabs-firmware-builder | `v2026.02.23` |
| `TTY_DEVICE` | Serial device path | `/dev/ttyUSB0` |

## Usage

```bash
docker run --rm \
  --device /dev/ttyUSB0 \
  -v /data:/data \
  -e DEVICE_NAME=ZBT-2 \
  -e FIRMWARE_TYPE=zigbee \
  -e FIRMWARE_VERSION=v2026.02.23 \
  -e TTY_DEVICE=/dev/ttyUSB0 \
  ghcr.io/<owner>/nabu-casa-updater
```

The container will:

1. Look up the matching firmware asset from the GitHub release
2. Download it to `/data/firmware/ZBT-2/zigbee_v2026.02.23/` (skipped if already present)
3. Probe the device to show current firmware
4. Flash the new firmware using `--profile zbt2`
5. Probe again to verify

## Building Locally

```bash
docker build -t nabu-casa-updater .
```
