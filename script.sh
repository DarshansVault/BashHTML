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

  while IFS= read -r match; do
    lineno=$(echo "$match" | cut -d: -f1)
    echo -e "  \033[0;31m[ERROR]\033[0m \033[1m$file\033[0m line ${lineno}: <input> has no label or aria-label"
    file_issues=$(( file_issues + 1 ))
    total_issues=$(( total_issues + 1 ))
  done < <(grep -n "<input" "$file" | grep -v 'aria-label=' | grep -v 'id=' || true)

  prev_line=0
  prev_tag=""
  for level in 1 2 3 4 5 6; do
    curr_line=$(grep -n "<h${level}" "$file" | head -1 | cut -d: -f1 || true)
    if [[ -n "$curr_line" && -n "$prev_tag" && "$curr_line" -lt "$prev_line" ]]; then
      echo -e "  \033[1;33m[WARN]\033[0m  \033[1m$file\033[0m line ${curr_line}: <h${level}> appears before <${prev_tag}>"
      file_issues=$(( file_issues + 1 ))
      total_issues=$(( total_issues + 1 ))
    fi
    if [[ -n "$curr_line" ]]; then
      prev_line=$curr_line
      prev_tag="h${level}"
    fi
  done

  if [[ $file_issues -eq 0 ]]; then
    clean_files=$(( clean_files + 1 ))
    echo -e "  \033[0;32m✔ No issues\033[0m"
  fi

done < <(find "$DIR" -type f -name "*.html" -print0)

echo -e "\033[1m  Accessibility Audit Summary\033[0m"

echo -e "  Files scanned  : \033[1m$total_files\033[0m"
echo -e "  Total issues   : \033[0;31m\033[1m$total_issues\033[0m"
echo -e "  Clean files    : \033[0;32m\033[1m$clean_files\033[0m"

log "Audit complete."