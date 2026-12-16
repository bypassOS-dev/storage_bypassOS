#!/usr/bin/env bash
set -euo pipefail

file="/var/bps/version/version.txt"
if [[ ! -f "$file" ]]; then
    echo "file /var/bps/version/version.txt not found! Trying to create..."
    mkdir -p "$(dirname "$file")"
    touch "$file"
    echo "000" > "$file"
fi


#======================== FOR FUNCTIONS ===============================
# Function in this block will split into version of update.



#======================================================================

version=$(<"$file")
