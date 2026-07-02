#!/usr/bin/env bash
set -euo pipefail

WORKSPACE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB_FILE="$WORKSPACE_ROOT/.connect_paths"

usage(){
  cat <<EOF
Usage: $0 -m MODE [-s NAME] SOURCE DEST

Modes:
  link    Create or update a symbolic link from DEST -> SOURCE
  bind    Use a bind mount (requires sudo) to mount SOURCE at DEST
  list    Show saved mappings
  remove  Remove a saved mapping by NAME (and unmount/remove link)

Options:
  -s NAME   Save the mapping under NAME in $DB_FILE
  -h        Show this help

Examples:
  $0 -m link /home/user/project /opt/myproject -s myproj
  $0 -m bind /data/store /mnt/store -s datamap
  $0 -m list
  $0 -m remove -s myproj
EOF
}

save_mapping(){
  name="$1"; mode="$2"; src="$3"; dst="$4"
  mkdir -p "$(dirname "$DB_FILE")"
  printf "%s|%s|%s|%s\n" "$name" "$mode" "$src" "$dst" >> "$DB_FILE"
}

list_mappings(){
  if [ ! -f "$DB_FILE" ]; then
    echo "No saved mappings at $DB_FILE"
    return
  fi
  nl -ba "$DB_FILE" | sed -n '1,200p' | awk -F"|" '{printf "%s: mode=%s src=%s dst=%s\n", NR, $2, $3, $4}'
}

remove_mapping(){
  name="$1"
  if [ ! -f "$DB_FILE" ]; then
    echo "No mappings to remove"
    return 1
  fi
  tmp=$(mktemp)
  found=0
  while IFS='|' read -r n m s d; do
    if [ "$n" = "$name" ]; then
      found=1
      # undo action
      if [ "$m" = "bind" ]; then
        if mountpoint -q "$d"; then
          sudo umount "$d" || true
        fi
      else
        if [ -L "$d" ]; then
          rm -f "$d"
        fi
      fi
    else
      printf "%s|%s|%s|%s\n" "$n" "$m" "$s" "$d" >> "$tmp"
    fi
  done < "$DB_FILE"
  mv "$tmp" "$DB_FILE"
  if [ $found -eq 1 ]; then
    echo "Removed mapping: $name"
    return 0
  else
    echo "Mapping not found: $name"
    return 2
  fi
}

if [ $# -eq 0 ]; then
  usage; exit 1
fi

MODE=""
SAVE_NAME=""
while getopts ":m:s:h" opt; do
  case $opt in
    m) MODE="$OPTARG" ;;
    s) SAVE_NAME="$OPTARG" ;;
    h) usage; exit 0 ;;
    :) echo "Option -$OPTARG requires an argument."; usage; exit 2 ;;
    \?) echo "Invalid option: -$OPTARG"; usage; exit 2 ;;
  esac
done
shift $((OPTIND-1))

case "$MODE" in
  list)
    list_mappings; exit 0 ;;
  remove)
    if [ -z "$SAVE_NAME" ]; then echo "-s NAME required for remove"; exit 2; fi
    remove_mapping "$SAVE_NAME"; exit $? ;;
esac

if [ $# -lt 2 ]; then
  echo "SOURCE and DEST required for mode $MODE"; usage; exit 2
fi

SRC="$1"
DST="$2"

if [ ! -e "$SRC" ]; then
  echo "Source does not exist: $SRC"; exit 3
fi

case "$MODE" in
  link)
    # create parent and symlink
    mkdir -p "$(dirname "$DST")"
    ln -sfn "$SRC" "$DST"
    echo "Created symlink: $DST -> $SRC"
    ;;
  bind)
    # bind mount (requires sudo)
    sudo mkdir -p "$DST"
    sudo mount --bind "$SRC" "$DST"
    echo "Bind-mounted: $SRC -> $DST"
    ;;
  *)
    echo "Unknown mode: $MODE"; usage; exit 2 ;;
esac

if [ -n "$SAVE_NAME" ]; then
  save_mapping "$SAVE_NAME" "$MODE" "$SRC" "$DST"
  echo "Saved mapping as '$SAVE_NAME' in $DB_FILE"
fi

exit 0
