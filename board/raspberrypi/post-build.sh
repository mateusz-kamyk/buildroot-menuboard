#!/bin/sh

set -u
set -e

if [ -e ${TARGET_DIR}/etc/inittab ]; then
    # Usuń getty z tty1 jeśli jakoś tam się znalazło
    sed -i '/^tty1::respawn/d' ${TARGET_DIR}/etc/inittab
# systemd - usuń symlink jeśli istnieje
elif [ -d ${TARGET_DIR}/etc/systemd ]; then
    rm -f "${TARGET_DIR}/etc/systemd/system/getty.target.wants/getty@tty1.service"
fi

# Mount point for the data partition (/dev/mmcblk0p7, see /etc/fstab)
mkdir -p "${TARGET_DIR}/data"
