#!/bin/bash
OS_DISK=$(lsblk -no PKNAME $(findmnt -n -o SOURCE /))

echo "=================================================="
echo "         🔍 USB HEALTH & HARDWARE DIAGNOSTIC      "
echo "=================================================="
echo "Available Targets:"
lsblk -dno NAME,SIZE,MODEL,TRAN | grep -v "$OS_DISK" | grep -E "usb|sata|nvme"
echo "--------------------------------------------------"

read -p "Enter the drive letter to inspect (e.g., sdb, sdc): " TARGET_LETTER
TARGET_LETTER=$(echo "$TARGET_LETTER" | tr -d '[:space:]/')
TARGET_DEV="/dev/$TARGET_LETTER"

if [ -z "$TARGET_LETTER" ] || [ "$TARGET_LETTER" == "$OS_DISK" ] || [ ! -b "$TARGET_DEV" ]; then
  echo "❌ Invalid drive selection."
  exit 1
fi

echo -e "\n[1] Pulling Hardware Data via Bus Controllers..."
# Match the storage block to its USB bus profile to check the version string
SYS_PATH=$(udevadm info -q path -n "$TARGET_DEV")
USB_DEV_DIR=$(echo "$SYS_PATH" | grep -oP '.*/usb\d+(/[^/]+)*' | head -n 1)

if [ -n "$USB_DEV_DIR" ] && [ -f "/sys$USB_DEV_DIR/version" ]; then
  USB_VER=$(cat "/sys$USB_DEV_DIR/version")
  USB_SPD=$(cat "/sys$USB_DEV_DIR/speed")
  echo "🔹 Hardware Interface Version : USB $USB_VER"
  echo "🔹 Port Link Negotiated Speed : $USB_SPD Mbps"
else
  echo "⚠️  Could not extract precise USB version (Drive may be on a virtual hub)."
fi

echo -e "\n[2] Checking Linux Kernel Log for Hardware Faults..."
# Scan dmesg log buffer for errors connected with this drive
FAULT_CHECK=$(dmesg | grep -i "$TARGET_LETTER" | grep -E -i "error|failed|corrupted|reset|bad")
if [ -z "$FAULT_CHECK" ]; then
  echo "✅ No active hardware errors or communication faults in kernel space."
else
  echo "⚠️  Found potential drive warnings in system logs:"
  echo "$FAULT_CHECK" | tail -n 3
fi

echo -e "\n[3] Running Fast Read Integrity Diagnostic..."
echo "Reading first 500MB to test sector access times..."
if dd if="$TARGET_DEV" of=/dev/null bs=4M count=125 status=progress; then
  echo "✅ Sectors are responsive. Read pass completed successfully."
else
  echo "❌ Error: Failed reading block structures. The drive might be dying."
fi
