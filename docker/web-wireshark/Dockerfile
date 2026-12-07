FROM debian:trixie

# Prevent interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive

# Set timezone to UTC
ENV TZ=UTC

# Set UTF-8 locale to avoid Qt warnings
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

# Skip docs, man pages and translations at unpack time (saves ~100MB)
RUN printf 'path-exclude /usr/share/doc/*\npath-exclude /usr/share/man/*\npath-exclude /usr/share/locale/*\n' > /etc/dpkg/dpkg.cfg.d/01-nodoc

# Official Debian mirrors are fast outside mainland China. Users in mainland
# China can uncomment the next line to use the Aliyun mirror instead.
# RUN sed -i 's|deb.debian.org|mirrors.aliyun.com|g' /etc/apt/sources.list.d/debian.sources

# Add xpra official repository
COPY pin-xpra /etc/apt/preferences.d/
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    && curl -fsSL -o /usr/share/keyrings/xpra.asc https://xpra.org/xpra.asc \
    && echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/xpra.asc] https://xpra.org trixie main" > /etc/apt/sources.list.d/xpra.list \
    && apt-get update

# Install xpra server components and dependencies
# Locking of xpra version is done in /etc/apt/preferences.d/pin-xpra
# Only server-side xpra packages are installed: the HTML5 client is provided
# by the GNS3 web UI (gns3-web-ui), so the GTK3 client stack, the
# audio/gstreamer stack and xpra-html5 are not needed.
# Codecs are kept explicitly for encoding performance.
RUN apt-get install -y --no-install-recommends \
    wireshark-common \
    wireshark \
    xpra-server \
    xpra-x11 \
    xpra-codecs \
    xvfb \
    x11-utils \
    xauth \
    && rm -rf /var/lib/apt/lists/*

# Metadata
LABEL maintainer="YueGuobin <yueguobin@outlook.com>"
LABEL description="Web Wireshark container with xpra for GNS3"

# Create gns3 user
RUN groupadd -g 1000 gns3 && \
    useradd -u 1000 -g gns3 -m -s /bin/bash gns3

# Create sessions directory with proper permissions
RUN mkdir -p /tmp/sessions && chmod 1777 /tmp/sessions

# Create XDG runtime directory for gns3 user
RUN mkdir -p /run/user/1000 && chown -R gns3:gns3 /run/user/1000 && chmod 700 /run/user/1000

# Set XDG environment variables
ENV XDG_RUNTIME_DIR=/run/user/1000

# Set default user
USER gns3

# No EXPOSE - port will be dynamically allocated
# Keep container running
CMD ["tail", "-f", "/dev/null"]
