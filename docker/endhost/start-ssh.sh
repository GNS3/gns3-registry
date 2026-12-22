#!/bin/sh

# Generate every host key the installed OpenSSH still supports
# (DSA was removed in OpenSSH 9.8 / dropped from Alpine >= 3.21),
# keeping keys that already exist on the /etc/ssh volume.
ssh-keygen -A

# The client key lives on the persistent /root/.ssh volume: only generate once
[ -f /root/.ssh/id_rsa ] || ssh-keygen -t rsa -b 2048 -f /root/.ssh/id_rsa -N ''

echo 'root:gns3' | chpasswd
sed -i "s/#PermitRootLogin prohibit-password/PermitRootLogin yes/" /etc/ssh/sshd_config

/usr/sbin/sshd && echo "SSHD started (PID: $(pgrep sshd))"

# The GNS3 telnet console is attached to PID 1 stdio: hand off to an
# interactive login shell so the container stays up and the console
# is usable (same pattern as ipterm's cli image).
exec /bin/bash -i -l
