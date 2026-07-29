#!/bin/bash

while true; do
  clear
  echo "=================================================="
  echo "         📖 USB TOOLKIT INTERACTIVE MANUAL        "
  echo "=================================================="
  echo "Select a category to view the module instructions:"
  echo "1) DOCUMENTATION & ENV       (Help Guide, Dependency Manager)"
  echo "2) ERASURE & FORMATTING      (Wipe, Advanced FS, Shred)"
  echo "3) STORAGE MANAGEMENT        (Rename, Resize, Mount)"
  echo "4) HARDWARE & DIAGNOSTICS    (Health Check, ISO Inspect)"
  echo "5) DEPLOYMENT & SNAPSHOTS    (Flash, Ventoy, Vault, Backup)"
  echo "6) Return to Main Menu"
  echo "=================================================="
  read -p "Select an option [1-6]: " HELP_CHOICE

  clear
  case $HELP_CHOICE in
    1)
      echo "=== 📖 DOCUMENTATION & ENV MODULES ==="
      echo "• View Toolkit Help Guide & How-To's:"
      echo "  Provides an interactive manual to learn the underlying mechanisms of each script module."
      echo "• Install / Update Core Package Dependencies:"
      echo "  Scans the system path for critical tool binaries (like parted, cryptsetup, and ventoy)."
      echo "  Automatically provisions or force-updates missing packages directly from Kali repositories."
      echo "  👉 Run this first on any fresh Kali Linux machine before using advanced options."
      ;;
    2)
      echo "=== 🧼 ERASURE & FORMATTING MODULES ==="
      echo "• Factory Reset & Wipe USB:"
      echo "  Zaps existing layouts and signatures to create a clean, single FAT32 partition."
      echo "• Format USB to Advanced FS:"
      echo "  Initializes alternative architectures. exFAT (large files), NTFS (native Windows),"
      echo "  or ext4 (native Linux which preserves permissions)."
      echo "• Securely Shred an Individual File:"
      echo "  Overwrites specific target file sectors 3 times with random patterns before destroying."
      ;;
    3)
      echo "=== 🔧 STORAGE MANAGEMENT MODULES ==="
      echo "• Quick Rename Existing USB Partition:"
      echo "  Changes the disk label text safely inside file allocation maps without erasing data."
      echo "• Resize/Shrink an Existing Partition:"
      echo "  Safely scales back filesystem boundaries to reclaim free, unallocated sector space."
      echo "• Mount / Unmount Storage Partitions Safely:"
      echo "  Locks partitions directly into your system directory tree or cleanly purges cached writes."
      ;;
    4)
      echo "=== 🩺 HARDWARE & IMAGE DIAGNOSTICS MODULES ==="
      echo "• Run Health & USB Version Diagnostics:"
      echo "  Interrogates hardware controllers for USB protocols (2.0 vs 3.0), checks kernel errors,"
      echo "  and runs a 500MB raw streaming speed pass."
      echo "• Deep Inspect an ISO Image Target:"
      echo "  Extracts metadata attributes, application IDs, and architecture maps from raw ISO targets."
      ;;
    5)
      echo "=== 💿 DEPLOYMENT & SNAPSHOT MODULES ==="
      echo "• Flash Bootable ISO Image to USB:"
      echo "  Directly writes operating system image matrices over all data blocks."
      echo "• Install Multi-ISO Multiboot Environment (Ventoy):"
      echo "  Deploys the Ventoy environment. Allows multi-booting by simply drag-and-dropping ISOs."
      echo "• Create Public / Encrypted Vault Split Drive:"
      echo "  Constructs a standard public segment alongside an enterprise-grade LUKS vault partition."
      echo "• Backup / Restore Full USB Images:"
      echo "  Generates or writes compressed block clones (.img.gz) of whole portable devices."
      ;;
    6)
      exit 0
      ;;
    *)
      echo "❌ Invalid choice." && sleep 1 && continue ;;
  esac

  echo "--------------------------------------------------"
  read -p "Press [Enter] to return to the Help Menu..."
done

