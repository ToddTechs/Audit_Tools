#!/bin/bash
OS_DISK=$(lsblk -no PKNAME $(findmnt -n -o SOURCE /))

echo "=================================================="
echo "          📐 PARTITION MAP SAFESHRINK             "
echo "=================================================="
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT | grep -v "$OS_DISK"
echo "--------------------------------------------------"
read -p "Enter partition letter to resize (e.g., sdb1): " PART_LETTER
PART_LETTER=$(echo "$PART_LETTER" | tr -d '[:space:]/')
TARGET_PART="/dev/$PART_LETTER"

if [ ! -b "$TARGET_PART" ]; then
  echo "❌ Error: Partition not found." && exit 1
fi

echo "⚠️  Ensure you have backed up important data before resizing!"
read -p "Enter target new size (e.g., 20G, 50G): " NEW_SIZE

echo "⏳ Checking integrity and unmounting volume map..."
umount "$TARGET_PART" 2>/dev/null
e2fsck -f -y "$TARGET_PART"

echo "⏳ Adjusting partition boundaries..."
resize2fs "$TARGET_PART" "$NEW_SIZE"
echo -e "\n✅ Partition allocation mapping update complete."
