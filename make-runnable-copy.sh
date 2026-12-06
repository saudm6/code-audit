#!/usr/bin/env bash
set -euo pipefail
audit="$1"; repo="$2"; dest="$3"
src="$audit/code/$repo"
[ -d "$src" ] || { echo "no such repo folder: $src"; exit 1; }
case "$dest" in "$audit"/scratch/*/*) ;; *) echo "destination must be inside $audit/scratch/<you>/"; exit 1 ;; esac
[ -e "$dest" ] && { echo "$dest already exists; reuse it"; exit 0; }
mkdir -p "$dest"
git -C "$src" archive HEAD | tar -x -C "$dest"
echo "ready: $dest ($(git -C "$src" rev-parse --short HEAD))"
