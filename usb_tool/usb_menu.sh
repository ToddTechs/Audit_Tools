#!/bin/bash

if [ "$EUID" -ne 0 ]; then
  echo "❌ Error: Please run this control menu with sudo."
  exit 1
fi

SCRIPT_DIR="$(dirname "$(readlink -f "$0" 2>/dev/null || greadlink -f "$0" 2>/dev/null || realpath "$0")")"

while true; do
  clear
  echo "=================================================="
  echo "        🛠️  KALI LINUX USB MANAGEMENT HUB          "
  echo "=================================================="
  echo "  📖 DOCUMENTATION & ENV"
  echo "   1) View Toolkit Help Guide & How-To's"
  echo "   2) Install / Update Core Package Dependencies"
  echo ""
  echo "  🧼 ERASURE & FORMATTING"
  echo "   3) Factory Reset & Wipe USB (FAT32 Layout)"
  echo "   4) Format USB to Advanced FS (exFAT, NTFS, ext4)"
  echo "   5) Securely Shred an Individual File"
  echo ""
  echo "  🔧 STORAGE MANAGEMENT"
  echo "   6) Quick Rename an Existing USB Partition"
  echo "   7) Resize/Shrink an Existing Partition"
  echo "   8) Mount / Unmount Storage Partitions Safely"
  echo ""
  echo "  🩺 HARDWARE & IMAGE DIAGNOSTICS"
  echo "   9) Run Health & USB Version Diagnostics"
  echo "   10) Deep Inspect an ISO Image Target"
  echo ""
  echo "  💿 DEPLOYMENT & SNAPSHOTS"
  echo "   11) Flash Bootable ISO Image to USB"
  echo "   12) Install Multi-ISO Multiboot Environment (Ventoy)"
  echo "   13) Create Public / Encrypted Vault Split Drive"
  echo "   14) Backup / Restore Full USB Images"
  echo ""
  echo "  🚪 SYSTEM"
  echo "   15) Exit"
  echo "=================================================="
  read -p "Select an option [1-15]: " MAIN_CHOICE

  case $MAIN_CHOICE in
    1)  bash "$SCRIPT_DIR/usb_help_logic.sh" ;;
    2)  bash "$SCRIPT_DIR/usb_deps_logic.sh" ;;
    3)  bash "$SCRIPT_DIR/usb_wipe_logic.sh" ;;
    4)  bash "$SCRIPT_DIR/usb_fs_logic.sh" ;;
    5)  bash "$SCRIPT_DIR/usb_shred_logic.sh" ;;
    6)  bash "$SCRIPT_DIR/usb_rename_logic.sh" ;;
    7)  bash "$SCRIPT_DIR/usb_resize_logic.sh" ;;
    8)  bash "$SCRIPT_DIR/usb_mount_logic.sh" ;;
    9)  bash "$SCRIPT_DIR/usb_health_logic.sh" ;;
    10) bash "$SCRIPT_DIR/usb_inspect_logic.sh" ;;
    11) bash "$SCRIPT_DIR/usb_flasher_logic.sh" ;;
    12) bash "$SCRIPT_DIR/usb_multiboot_logic.sh" ;;
    13) bash "$SCRIPT_DIR/usb_crypto_logic.sh" ;;
    14) bash "$SCRIPT_DIR/usb_backup_logic.sh" ;;
    15) echo "Exiting Hub. Goodbye!" && exit 0 ;;
    *)  echo "❌ Invalid choice." && sleep 1.5 ;;
  esac
  
  if [ "$MAIN_CHOICE" -ge 1 ] && [ "$MAIN_CHOICE" -le 14 ]; then
    read -p "Press [Enter] to return to Main Menu..."
  fi
done
