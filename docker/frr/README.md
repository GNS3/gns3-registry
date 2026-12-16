# gns3/frr

Docker image for [FRRouting (FRR)](https://frrouting.org) intended to run as a
GNS3 **Docker router node**. It boots into a working routing stack and drops the
GNS3 console straight into `vtysh`.

## What's inside

- Base: `debian:trixie-slim` (Debian 13, current stable) + FRR **10.7** from the
  official FRRouting repository (`deb.frrouting.org`, component `frr-stable`;
  Debian main only ships `frr` 10.3). Pin a different component with
  `--build-arg FRR_COMPONENT=frr-testing` if you want to track pre-releases.
- Daemons: **all protocol daemons start by default** (the `FRR_PROFILE`
  fallback is `full`, matching containerlab's frr kind default). Narrow the set
  via the GNS3 environment variable (`full|standard|lite`) or from the console:
  edit `/etc/frr/daemons` and run `/usr/lib/frr/frrinit.sh restart`. The
  `FRRDockerLite` appliance sets `FRR_PROFILE=lite` (ospfd + ospf6d only) for
  the smallest footprint.
- Integrated vtysh config (`service integrated-vtysh-config`).
- `/usr/lib/frr/docker-start` — GNS3-tailored start: enables forwarding, starts
  the daemons under `watchfrr`, then hands the console to a login shell whose
  `/root/.profile` launches `vtysh`.

## Build

```bash
cd docker/frr
docker build -t gns3/frr .
```

Use it from the `FRR (Docker)` appliance (`appliances/frr-docker.gns3a`), which
references `gns3/frr:latest`.

### Domestic (China) mirror — optional

Pass `APT_MIRROR` to fetch the Debian apt packages from a China mirror
instead of the official Debian sources. Any host that serves both `/debian` and
`/debian-security` works. Note that `frr` itself always comes from
`deb.frrouting.org`, which has no domestic mirror:

```bash
# Tsinghua (tuna)
docker build --build-arg APT_MIRROR=mirrors.tuna.tsinghua.edu.cn -t gns3/frr .
# USTC
docker build --build-arg APT_MIRROR=mirrors.ustc.edu.cn -t gns3/frr .
# Aliyun
docker build --build-arg APT_MIRROR=mirrors.aliyun.com -t gns3/frr .
```

Leave `APT_MIRROR` unset (default) to build against the official Debian sources.

## Running standalone (outside GNS3)

```bash
docker run -it --rm --privileged gns3/frr
```

You land in `vtysh`. Type `exit` for a shell, `vtysh` to return.

## Notes / gotchas

- **Console model.** GNS3 attaches the telnet console to the container's PID 1,
  so the start script runs the daemons in the background (under `watchfrr`) and
  keeps an interactive login shell in the foreground. Exiting the shell stops the
  node, just like other GNS3 Docker appliances.
- **Config persistence.** The appliances declare `/etc/frr` as an
  `extra_volumes` entry, so GNS3 backs it with a directory under the project's
  files (seeded from the image's defaults on first start, then never touched
  by GNS3 again). Configs survive `stop`/`start` as well as node
  `delete`/re-creation within the same project, and are directly visible on
  the GNS3 server host. Save running configs with `write memory` from `vtysh`.
- **Bridge forwarding on the host.** Direct Docker↔Docker links in GNS3 are
  bridged in userspace by uBridge and do **not** traverse host netfilter, so
  they are unaffected by `bridge-nf-call`. The classic `bridge-nf-call`/FORWARD
  DROP gotcha only bites when traffic crosses a **kernel bridge segment** — e.g.
  FRR ↔ builtin Ethernet Switch / Cloud / NAT. If peers behind such a segment
  fail to establish adjacencies, disable the three `bridge-nf-call` sysctls:
  ```bash
  sysctl -w net.bridge.bridge-nf-call-ip6tables=0
  sysctl -w net.bridge.bridge-nf-call-iptables=0
  sysctl -w net.bridge.bridge-nf-call-arptables=0
  ```
