#!/usr/bin/env bash
set -euo pipefail

log() {
  echo -e "\033[0;36m[$(date '+%Y-%m-%d %H:%M:%S')]\033[0m $*"
}

if [[ $# -lt 1 ]]; then
  echo -e "\033[0;31mUsage: $0 <directory>\033[0m "
  exit 1
fi

DIR="$1"

if [[ ! -d "$DIR" ]]; then
  echo -e "\033[0;31mError: '$DIR' does not exist or is not a directory.\033[0m"
  exit 1
fi

log "Starting accessibility audit on: \033[1m$DIR\033[0m"
total_files=0
total_issues=0
clean_files=0

while IFS= read -r -d '' file; do
  total_files=$(( total_files + 1 ))
  file_issues=0

  log "Scanning: $file"

  while IFS= read -r match; do
    lineno=$(echo "$match" | cut -d: -f1)
    echo -e "  \033[0;31m[ERROR]\033[0m \033[1m$file\033[0m line ${lineno}: <img> missing alt attribute"
    file_issues=$(( file_issues + 1 ))
    total_issues=$(( total_issues + 1 ))
  done < <(grep -n "<img" "$file" | grep -v "alt=" || true)

done