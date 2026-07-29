#!/bin/bash
OS_DISK=$(lsblk -no PKNAME $(findmnt -n -o SOURCE /))

echo "=================================================="
echo "          🏷️  USB QUICK RELABEL TOOL               "
echo "=================================================="
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT | grep -v "$OS_DISK"
echo "--------------------------------------------------"

read -p "Enter the partition letter to rename (e.g., sdb1, sdc1): " PART_LETTER
PART_LETTER=$(echo "$PART_LETTER" | tr -d '[:space:]/')
TARGET_PART="/dev/$PART_LETTER"

if [ ! -b "$TARGET_PART" ]; then
  echo "❌ Partition does not exist. Exiting."
  exit 1
fi

read -p "Enter new USB label (Max 11 characters): " NEW_LABEL
NEW_LABEL=$(echo "$NEW_LABEL" | tr -d '[:space:]' | tr 'a-z' 'A-Z' | cut -c 1-11)

if [ -z "$NEW_LABEL" ]; then
  echo "❌ Label cannot be blank."
  exit 1
fi

echo "⏳ Relabeling partition to $NEW_LABEL..."
fatlabel "$TARGET_PART" "$NEW_LABEL"

echo -e "\n✅ Success! Label updated to: $(fatlabel $TARGET_PART)"
