#!/bin/bash
OS_DISK=$(lsblk -no PKNAME $(findmnt -n -o SOURCE /))

echo "=================================================="
echo "         💿 MULTI-ISO MULTIBOOT INSTALLER          "
echo "=================================================="
echo "This module sets up your USB so you can boot multiple"
echo "ISOs simply by dragging and dropping them into the drive."
echo "--------------------------------------------------"
lsblk -dno NAME,SIZE,MODEL,TRAN | grep -v "$OS_DISK" | grep -E "usb|sata|nvme"
echo "--------------------------------------------------"

read -p "Enter the drive letter to install Ventoy on (e.g., sdb, sdc): " TARGET_LETTER
TARGET_LETTER=$(echo "$TARGET_LETTER" | tr -d '[:space:]/')
TARGET_DEV="/dev/$TARGET_LETTER"

if [ -z "$TARGET_LETTER" ] || [ "$TARGET_LETTER" == "$OS_DISK" ] || [ ! -b "$TARGET_DEV" ]; then
  echo "❌ Invalid drive selection."
  exit 1
fi

echo -e "\n⚠️  CRITICAL WARNING ⚠️"
echo "This will format $TARGET_DEV and erase all data to install Ventoy!"
read -p "Type 'VENTOY' to proceed: " CONFIRM
if [ "$CONFIRM" != "VENTOY" ]; then
  echo "Installation canceled."
  exit 1
fi

# Ensure ventoy CLI is installed on Kali
if ! command -v ventoy &> /dev/null; then
  echo "⏳ Ventoy package not found. Installing via apt..."
  apt-get update && apt-get install -y ventoy
fi

echo "⏳ Unmounting existing partitions..."
umount ${TARGET_DEV}* 2>/dev/null

echo "🚀 Installing Ventoy to $TARGET_DEV..."
# -I forces installation, -s enables secure boot support
ventoy -I -s "$TARGET_DEV"

echo -e "\n✅ Success! Ventoy installed. Just copy your ISOs to the main USB partition."
