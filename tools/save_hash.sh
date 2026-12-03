#!/usr/bin/env bash
# The owner's save folder as one short hash (every file under saves/ and the account files beside it).
#   bash tools/save_hash.sh            prints the hash
#   bash tools/save_hash.sh <hash>     prints "unchanged" or "CHANGED" against an earlier one (exit 1 when changed)
h="$( (cd "$APPDATA/Deckbuilder-RPG" 2>/dev/null && find saves -type f -exec md5sum {} + 2>/dev/null | sort -k2; ls *.json 2>/dev/null | xargs -r md5sum) | md5sum | cut -c1-12)"
if [ -z "$1" ]; then echo "$h"; elif [ "$1" = "$h" ]; then echo "saves unchanged ($h)"; else echo "saves CHANGED ($1 -> $h)"; exit 1; fi
