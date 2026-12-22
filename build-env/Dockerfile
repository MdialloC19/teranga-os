# SPDX-License-Identifier: GPL-3.0-or-later
FROM debian:bookworm

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
       live-build debootstrap jq git cpio xorriso squashfs-tools \
       grub-efi-amd64-bin grub-pc-bin syslinux-common isolinux mtools dosfstools \
       debian-archive-keyring gcc libc6-dev make util-linux gnupg rsync \
       xz-utils bzip2 zstd file python3 ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /work
ENTRYPOINT ["bash", "scripts/build-edition.sh"]
