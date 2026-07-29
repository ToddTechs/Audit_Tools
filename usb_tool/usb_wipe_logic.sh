#!/bin/bash
# Safety Isolation: Find and hide the OS root disk
OS_DISK=$(lsblk -no PKNAME $(findmnt -n -o SOURCE /))

echo "=================================================="
echo "          🎛️ USB FACTORY RESET ENGINE             "
echo "=================================================="
echo "Detected available storage drives (OS drive [$OS_DISK] hidden):"
echo "--------------------------------------------------"
lsblk -dno NAME,SIZE,MODEL,TRAN | grep -v "$OS_DISK" | grep -E "usb|sata|nvme"
echo "--------------------------------------------------"

read -p "Enter the drive letter to format (e.g., sdb, sdc): " TARGET_LETTER
TARGET_LETTER=$(echo "$TARGET_LETTER" | tr -d '[:space:]/')
TARGET_DEV="/dev/$TARGET_LETTER"

if [ -z "$TARGET_LETTER" ] || [ "$TARGET_LETTER" == "$OS_DISK" ] || [ ! -b "$TARGET_DEV" ]; then
  echo "❌ Invalid or protected drive selection. Exiting."
  exit 1
fi

echo -e "\n⚠️  CRITICAL WARNING ⚠️"
echo "You have selected the following drive to be PERMANENTLY wiped:"
lsblk -dno NAME,SIZE,MODEL "$TARGET_DEV"
echo "--------------------------------------------------"
read -p "Type 'RESET' to confirm this is the correct drive: " CONFIRM_KEY
if [ "$CONFIRM_KEY" != "RESET" ]; then
  echo "Operation canceled safely."
  exit 1
fi

echo -e "\nSelect Wipe Type:"
echo "1) Quick Wipe   (Instantly zaps partition layout - 2 seconds)"
echo "2) Secure Wipe  (Fills whole drive with zeros - takes minutes)"
read -p "Enter option (1 or 2): " WIPE_OPT

# Optional Custom Label Integration
read -p "Enter a custom name for your USB (Max 11 chars, Leave blank for generic): " USB_LABEL
USB_LABEL=$(echo "$USB_LABEL" | tr -d '[:space:]' | tr 'a-z' 'A-Z' | cut -c 1-11)

echo "⏳ Unmounting existing partitions..."
umount ${TARGET_DEV}* 2>/dev/null
wipefs -a "$TARGET_DEV"

if [ "$WIPE_OPT" == "2" ]; then
  echo "⏳ Performing secure overwrite. Do not unplug..."
  dd if=/dev/zero of="$TARGET_DEV" bs=4M status=progress oflag=sync
else
  echo "⏳ Performing instant quick wipe..."
  dd if=/dev/zero of="$TARGET_DEV" bs=512 count=4096 status=none
fi

echo "⏳ Creating a single, unified partition table..."
parted -s "$TARGET_DEV" mktable msdos mkpart primary fat32 0% 100%
partprobe "$TARGET_DEV"
sleep 1

echo "⏳ Initializing FAT32 file system..."
if [ -z "$USB_LABEL" ]; then
  mkfs.vfat -F 32 "${TARGET_DEV}1"
else
  mkfs.vfat -F 32 -n "$USB_LABEL" "${TARGET_DEV}1"
fi

echo -e "\n✅ Success! USB drive factory reset complete."
