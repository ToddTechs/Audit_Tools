#!/bin/bash

echo "=================================================="
echo "         🪓 SECURE TARGETED FILE SHREDDER         "
echo "=================================================="
read -e -p "Enter the full path to the file you want to destroy: " TARGET_FILE
TARGET_FILE=$(echo "$TARGET_FILE" | sed -e "s/^'//" -e "s/'$//" -e 's/^"//' -e 's/"$//' -e 's/\\//g')

if [ ! -f "$TARGET_FILE" ]; then
  echo "❌ Error: File does not exist."
  exit 1
fi

echo -e "\n🔥 CRITICAL WARNING 🔥"
echo "You are about to permanently shred: $(basename "$TARGET_FILE")"
echo "This cannot be undone by recovery software."
echo "--------------------------------------------------"
read -p "Type 'SHRED' to permanently destroy this file: " CONFIRM

if [ "$CONFIRM" != "SHRED" ]; then
  echo "Shredding aborted safely."
  exit 1
fi

echo "⏳ Shredding file (3 overwrite passes + zero out + delete)..."
shred -u -v -z -n 3 "$TARGET_FILE"

echo -e "\n✅ Success! File has been completely vaporized."
