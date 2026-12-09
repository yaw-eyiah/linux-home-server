#!/bin/bash

dir="$1"

top="${2:-5}"

if [ -z "$dir" ]; then
   echo "Usage: $0 /path/to/folder"
   exit 1
fi

if [ ! -d "$dir" ]; then 
   echo "Error: $dir is not a folder"
   exit 1
fi

find "$dir" -maxdepth 1 -type f | while read -r file; do
      name=$(basename "$file") 
      if [[ "$name" == *.* ]]; then
          echo "${name##*.}" | tr '[:upper:]' '[:lower:]'
      else 
          echo "none"
      fi
done | sort | uniq -c | sort -rn | head -n "$top" 

total=$(find "$dir" -maxdepth 1 -type f | wc -l)
echo "Total files: $total"
