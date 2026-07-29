#!/bin/bash
OS_DISK=$(lsblk -no PKNAME $(findmnt -n -o SOURCE /))

echo "=================================================="
echo "         🔌 COCKPIT STORAGE MOUNT ENGINE          "
echo "=================================================="
echo "1) Mount a Partition"
echo "2) Unmount a Mounted Partition"
read -p "Select action (1-2): " MOUNT_OPT

if [ "$MOUNT_OPT" == "1" ]; then
  lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT | grep -v "$OS_DISK"
  read -p "Enter partition to mount (e.g., sdb1): " PART_LETTER
  TARGET_PART="/dev/$PART_LETTER"
  
  MNT_DIR="/mnt/usb_$PART_LETTER"
  mkdir -p "$MNT_DIR"
  if mount "$TARGET_PART" "$MNT_DIR"; then
    echo "✅ Success! Partition mounted to: $MNT_DIR"
  else
    echo "❌ Mounting action failed."
  fi
elif [ "$MOUNT_OPT" == "2" ]; then
  df -h | grep -E "usb|sd"
  read -p "Enter partition to unmount (e.g., sdb1): " PART_LETTER
  if umount "/dev/$PART_LETTER" 2>/dev/null; then
    sync
    echo "✅ Safely unmounted. You can now pull the drive out."
  else
    echo "❌ Failed to unmount. Device might be busy."
  fi
fi
