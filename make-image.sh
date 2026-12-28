#!/bin/bash
#
# Create a disk image that can be written to an SD card or USB drive, with the
# boot files in a FAT32 partition. Root privileges are not needed.
#
# Usage: make-image.sh <directory with the boot files> <output image>
#
# Requires dosfstools, fdisk and mtools.
#
set -euo pipefail

if [ $# -ne 2 ]; then
    echo "Usage: $0 <directory with the boot files> <output image>" >&2
    exit 1
fi

FILES_DIR=$1
IMAGE=$2

SECTOR_SIZE=512
PART_START=2048                          # 1 MiB
PART_SECTORS=$((128 * 1024 * 1024 / SECTOR_SIZE))

for file in RPI_EFI.fd config.txt bcm2712-rpi-5-b.dtb bcm2712d0-rpi-5-b.dtb; do
    if [ ! -s "${FILES_DIR}/${file}" ]; then
        echo "Missing file: ${FILES_DIR}/${file}" >&2
        exit 1
    fi
done

rm -f "${IMAGE}"
truncate -s $(((PART_START + PART_SECTORS) * SECTOR_SIZE)) "${IMAGE}"

# Type 0xc is FAT32 with LBA.
sfdisk --quiet "${IMAGE}" <<EOF
label: dos
start=${PART_START}, size=${PART_SECTORS}, type=c, bootable
EOF

mkfs.fat -F 32 -n RPI5-UEFI -h ${PART_START} --offset ${PART_START} \
    "${IMAGE}" $((PART_SECTORS * SECTOR_SIZE / 1024)) > /dev/null

mcopy -i "${IMAGE}@@$((PART_START * SECTOR_SIZE))" "${FILES_DIR}"/* ::

echo "Created ${IMAGE}"
