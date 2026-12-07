# Web Wireshark Docker Image

## Overview

Docker image for Web Wireshark - provides browser-based packet capture viewing using xpra HTML5 client and Wireshark.

## Features

- **xpra server** - Serves the Wireshark window to the browser over WebSocket
- **Wireshark** - Network protocol analyzer for packet capture
- **Non-root user** - Runs as gns3 user (UID 1000) for better security

Note: the xpra HTML5 client is provided by the GNS3 web UI (gns3-web-ui), so
this image does not bundle the client stack or `xpra-html5`.

## Size Optimizations

The image installs packages with `--no-install-recommends` and only server-side
xpra components (`xpra-server`, `xpra-x11`, `xpra-codecs`), skipping the GTK3
client stack and the audio/gstreamer stack. Docs, man pages and translations
are excluded via dpkg `path-exclude`. This keeps the image at ~860MB instead
of ~2GB. Codecs are kept explicitly for encoding performance.

## Build

```bash
docker build -t gns3/web-wireshark:latest .
```

## Environment Variables

| Variable | Value | Description |
|----------|-------|-------------|
| DEBIAN_FRONTEND | noninteractive | Skip apt prompts |
| TZ | UTC | Timezone |
| LANG | C.UTF-8 | UTF-8 locale |
| LC_ALL | C.UTF-8 | UTF-8 locale |
| XDG_RUNTIME_DIR | /run/user/1000 | Runtime directory |

## Ports

Dynamic - Port will be dynamically allocated at runtime by GNS3.

## Usage

This image is used by GNS3 Web Wireshark integration. The container runs with `tail -f /dev/null` to stay alive and is managed by GNS3 which handles:

1. Container lifecycle (create/start/stop/delete)
2. xpra session management
3. Wireshark launch with capture stream

## Security Notes

- Runs as non-root user `gns3` (UID 1000)
- Sessions directory at `/tmp/sessions` with proper permissions (1777)

## Base Image

- **Debian Trixie** (13) - Latest stable Debian

## License

GPL-3.0-or-later - See LICENSE file
