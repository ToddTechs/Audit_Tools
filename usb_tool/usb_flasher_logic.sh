#!/bin/bash
OS_DISK=$(lsblk -no PKNAME $(findmnt -n -o SOURCE /))

echo "=================================================="
echo "          💿 ISO / IMAGE BOOTABLE FLASHER          "
echo "=================================================="

read -e -p "Drag & drop or type path to your ISO file: " ISO_PATH
# Clean up drag-and-drop strings containing escaping characters or quotes
ISO_PATH=$(echo "$ISO_PATH" | sed -e "s/^'//" -e "s/'$//" -e 's/^"//' -e 's/"$//' -e 's/\\//g')

if [ ! -f "$ISO_PATH" ]; then
  echo "❌ Error: The ISO file does not exist at that path."
  exit 1
fi

echo -e "\nAvailable Targets (OS drive hidden):"
lsblk -dno NAME,SIZE,MODEL,TRAN | grep -v "$OS_DISK" | grep -E "usb|sata|nvme"
echo "--------------------------------------------------"
read -p "Enter the drive letter to flash onto (e.g., sdb, sdc): " TARGET_LETTER
TARGET_LETTER=$(echo "$TARGET_LETTER" | tr -d '[:space:]/')
TARGET_DEV="/dev/$TARGET_LETTER"

if [ -z "$TARGET_LETTER" ] || [ "$TARGET_LETTER" == "$OS_DISK" ] || [ ! -b "$TARGET_DEV" ]; then
  echo "❌ Invalid or protected drive selection."
  exit 1
fi

echo -e "\n⚠️  CRITICAL WARNING ⚠️"
echo "Target Drive: $(lsblk -dno MODEL,SIZE "$TARGET_DEV")"
echo "Everything on this drive will be overwritten by: $(basename "$ISO_PATH")"
echo "--------------------------------------------------"
read -p "Type 'FLASH' to execute writing process: " CONFIRM
if [ "$CONFIRM" != "FLASH" ]; then
  echo "Flashing process canceled."
  exit 1
fi

echo "⏳ Unmounting target partitions..."
umount ${TARGET_DEV}* 2>/dev/null

echo "🚀 Flashing image data to drive. This may take a while..."
dd if="$ISO_PATH" of="$TARGET_DEV" bs=4M status=progress oflag=sync

echo "⏳ Flushing file caches to storage device..."
sync

echo -e "\n✅ Success! Bootable drive creation complete."
