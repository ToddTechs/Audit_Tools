#!/bin/bash
echo "=================================================="
echo "         🔎 ISO DEEP PAYLOAD EXAMINER             "
echo "=================================================="
read -e -p "Drag & drop or type path to your ISO file: " ISO_PATH
ISO_PATH=$(echo "$ISO_PATH" | sed -e "s/^'//" -e "s/'$//" -e 's/^"//' -e 's/"$//' -e 's/\\//g')

if [ ! -f "$ISO_PATH" ]; then
  echo "❌ Error: File not found." && exit 1
fi

echo -e "\n--- Structural Properties ---"
file "$ISO_PATH"
echo "-----------------------------"
echo "File Size: $(du -sh "$ISO_PATH" | cut -f1)"

if isoinfo -d -i "$ISO_PATH" &>/dev/null; then
  echo -e "\n--- Embedded Metadata Volume Identifiers ---"
  isoinfo -d -i "$ISO_PATH" | grep -E "Volume id|Platform id|Application id"
fi
echo -e "\n✅ Inspection sequence completed successfully."
