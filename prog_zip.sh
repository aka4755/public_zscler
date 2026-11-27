#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

# Accept filename from the first command-line argument, or prompt the user
TARGET_FILE="$1"

if [ -z "$TARGET_FILE" ]; then
  read -rp "Enter the path of the file to zip: " TARGET_FILE
fi

# Verify the file exists
if [ ! -f "$TARGET_FILE" ]; then
  echo "Error: File '$TARGET_FILE' does not exist." >&2
  exit 1
fi

# Base name of the input file without path/extension for naming
BASE_NAME=$(basename "$TARGET_FILE" | cut -f 1 -d '.')

# Target nested counts
COUNTS=(3 5 7 10 15)

echo "Starting nested compression for: $TARGET_FILE"

for n in "${COUNTS[@]}"; do
  curr="$TARGET_FILE"
  
  for ((i=1; i<=n; i++)); do
    if [ "$i" -eq "$n" ]; then
      next="${BASE_NAME}_nested_${n}x.zip"
    else
      next="tmp_${BASE_NAME}_${n}_${i}.zip"
    fi
    
    zip -q "$next" "$curr"
    
    # Remove the intermediate zip file to save disk space
    if [ "$curr" != "$TARGET_FILE" ]; then
      rm "$curr"
    fi
    
    curr="$next"
  done
  
  echo "✔ Successfully generated: ${BASE_NAME}_nested_${n}x.zip"
done

echo "Done. All nested archives created."
