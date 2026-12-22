# Optional closer apk mirror, e.g.
#   docker build --build-arg APK_MIRROR=mirrors.tuna.tsinghua.edu.cn ...
FROM alpine:3.23

LABEL maintainer="developers@gns3.net"

ARG APK_MIRROR=dl-cdn.alpinelinux.org
RUN sed -i "s|dl-cdn.alpinelinux.org|$APK_MIRROR|g" /etc/apk/repositories \
    && apk add --no-cache \
    openssh \
    mtr \
    nmap \
    nmap-scripts \
    nmap-ncat \
    nmap-nping \
    iperf \
    iperf3 \
    socat \
    vim \
    nano \
    curl \
    links \
    iputils \
    busybox-extras \
    bind-tools \
    rsync \
    bash

VOLUME ["/root/.ssh", "/etc/ssh", "/data"]

COPY start-ssh.sh /bin/start-ssh.sh
RUN chmod +x /bin/start-ssh.sh

CMD ["/bin/start-ssh.sh"]
