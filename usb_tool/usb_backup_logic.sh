#!/bin/bash
OS_DISK=$(lsblk -no PKNAME $(findmnt -n -o SOURCE /))

echo "=================================================="
echo "        💾 USB FAST BACKUP & RESTORE TOOL         "
echo "=================================================="
echo "1) Create Compressed Backup Image (.img.gz)"
echo "2) Restore Backup Image onto a USB"
read -p "Select action (1 or 2): " BACKUP_OPT

echo -e "\nAvailable Targets (OS drive hidden):"
lsblk -dno NAME,SIZE,MODEL,TRAN | grep -v "$OS_DISK" | grep -E "usb|sata|nvme"
echo "--------------------------------------------------"
read -p "Enter the drive letter (e.g., sdb, sdc): " TARGET_LETTER
TARGET_LETTER=$(echo "$TARGET_LETTER" | tr -d '[:space:]/')
TARGET_DEV="/dev/$TARGET_LETTER"

if [ -z "$TARGET_LETTER" ] || [ "$TARGET_LETTER" == "$OS_DISK" ] || [ ! -b "$TARGET_DEV" ]; then
  echo "❌ Invalid or protected drive selection."
  exit 1
fi

if [ "$BACKUP_OPT" == "1" ]; then
  read -e -p "Enter full path where you want to SAVE the image (e.g., /home/kali/usb_backup.img.gz): " SAVE_PATH
  echo "⏳ Unmounting target partitions..."
  umount ${TARGET_DEV}* 2>/dev/null
  echo "🚀 Reading and compressing drive data... Please wait."
  dd if="$TARGET_DEV" bs=4M status=progress | gzip > "$SAVE_PATH"
  sync
  echo "✅ Backup saved successfully to: $SAVE_PATH"
  
elif [ "$BACKUP_OPT" == "2" ]; then
  read -e -p "Enter full path to the .img.gz file to RESTORE: " RESTORE_PATH
  if [ ! -f "$RESTORE_PATH" ]; then
    echo "❌ Backup file not found."
    exit 1
  fi
  echo -e "\n⚠️ WARNING: Everything on $TARGET_DEV will be completely overwritten!"
  read -p "Type 'RESTORE' to confirm: " CONFIRM
  if [ "$CONFIRM" != "RESTORE" ]; then
    echo "Restoration canceled."
    exit 1
  fi
  echo "⏳ Unmounting target partitions..."
  umount ${TARGET_DEV}* 2>/dev/null
  echo "🚀 Decompressing and flashing backup image to drive..."
  gunzip -c "$RESTORE_PATH" | dd of="$TARGET_DEV" bs=4M status=progress oflag=sync
  echo "✅ Restoration complete."
else
  echo "❌ Invalid option."
fi
