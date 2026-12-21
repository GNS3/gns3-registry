Kernel NFS server
-----------------

This container provides a kernel-based NFSv3/NFSv4 server for GNS3
topologies, built on top of Alpine Linux ``nfs-utils``.

Because the kernel ``nfsd`` service must be able to mount the nfsd pseudo
filesystem inside the container, the node must run in privileged mode
(the appliance file already declares ``privileged: true``), and the host
running the GNS3 server must provide the ``nfsd`` kernel module.

The server is fully configured through environment variables, which you
can edit in the node template. Variables are intentionally named ``NFS_*``
and not ``GNS3_*``: entries with the ``GNS3_`` prefix are consumed by the
GNS3 server itself and are never forwarded into the container.

Exporting host directories
==========================

The kernel nfsd can only export filesystems that support NFS file handles
(ext4, xfs, btrfs, zfs...). The container root filesystem is overlayfs,
which cannot be exported, so to serve host files, bind a host directory
onto the export path in the node settings ("Additional volumes"):

.. code:: text

    /home/user/data:/export

This requires host binds to be enabled on the GNS3 server
(``allow_host_binds`` in the ``[Docker]`` section of its config,
optionally restricted with ``host_bind_roots``). Without a bind the
appliance serves an empty scratch share backed by a docker volume.

Environment variables
=====================

========================  ==================================================
Variable                  Description
========================  ==================================================
NFS_EXPORT_PATH           Directory to export (default ``/export``)
NFS_EXPORT_CLIENTS        Client pattern allowed to mount the export
                          (default ``*``, any client)
NFS_EXPORT_FLAGS          Export options (default
                          ``rw,sync,no_subtree_check,no_root_squash``)
NFS_VERSIONS              NFS versions to serve (default ``3,4``)
NFS_THREADS               Kernel nfsd threads (default ``8``)
NFS_MOUNTD_PORT           Fixed mountd port for NFSv3 (default ``20048``)
NFS_STATD_PORT            Fixed statd port for NFSv3 (default ``662``)
NFS_EXTRA_EXPORTS         Extra verbatim lines appended to ``/etc/exports``,
                          e.g. ``/export/pub 10.0.0.0/8(ro)``. The exported
                          directories must exist and sit on an exportable
                          filesystem; subdirectories of the main export do.
                          Multiple lines can be given separated by newlines
========================  ==================================================

Mounting from a client
======================

.. code:: bash

    # NFSv3
    mount -t nfs -o vers=3 <container-ip>:/export /mnt
    # NFSv4 - the main export acts as the v4 root (fsid=0)
    mount -t nfs4 <container-ip>:/ /mnt

Subdirectories of the main export can be mounted over NFSv3 by their
container path (``<container-ip>:/export/pub``) and over NFSv4 by their
path below the v4 root (``<container-ip>:/pub``).

Build, run and publish
======================

.. code:: bash

    docker build -t gns3/nfs-server .
    docker run --privileged gns3/nfs-server
    docker push gns3/nfs-server
