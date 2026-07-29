#!/bin/bash

# Ensure root privileges
if [ "$EUID" -ne 0 ]; then
  echo "❌ Error: Please run this script with sudo."
  exit 1
fi

echo "=================================================="
echo "        📦 USB TOOLKIT DEPENDENCY ENGINE          "
echo "=================================================="
echo "⏳ Syncing Kali package repositories (apt update)..."
apt-get update -y

# Explicit list of required APT packages
PACKAGES=("parted" "dosfstools" "exfatprogs" "ntfs-3g" "cryptsetup" "ventoy" "genisoimage")

echo -e "\n⏳ Checking and installing background tools..."

FAILED=0

for PACKAGE in "${PACKAGES[@]}"; do
  echo -n "Checking $PACKAGE... "
  
  # Check if package is installed via dpkg query
  if dpkg -s "$PACKAGE" &>/dev/null; then
    echo "✅ Already Installed"
  else
    echo "➕ Missing. Installing now..."
    # Install specific package directly with standard yes assumptions
    if apt-get install -y "$PACKAGE"; then
      echo "✅ Successfully installed $PACKAGE"
    else
      echo "❌ Failed to install $PACKAGE"
      FAILED=$((FAILED + 1))
    fi
  fi
done

echo "--------------------------------------------------"
if [ "$FAILED" -eq 0 ]; then
  echo -e "✅ Success! All dependencies are verified and ready to use."
else
  echo -e "⚠️ Completed with errors. $FAILED package(s) failed to configure."
fi
