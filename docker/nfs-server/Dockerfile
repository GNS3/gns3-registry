# Optional build argument to use a closer apk mirror, e.g.
#   docker build --build-arg ALPINE_MIRROR=mirrors.tuna.tsinghua.edu.cn ...
FROM alpine:3.22

LABEL maintainer="developers@gns3.net"

ARG ALPINE_MIRROR=dl-cdn.alpinelinux.org
RUN sed -i "s|dl-cdn.alpinelinux.org|$ALPINE_MIRROR|g" /etc/apk/repositories \
    && apk add --no-cache nfs-utils rpcbind

COPY start.sh /start.sh
RUN chmod +x /start.sh

VOLUME ["/export"]

CMD ["/bin/sh", "/start.sh"]
