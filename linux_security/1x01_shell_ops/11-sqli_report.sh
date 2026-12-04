#!/bin/bash
grep -iF "$2" "$1" | awk '{ gsub(/\[/, "", $4); gsub(/\]/, "", $5); print $4 " " $5 "," $1 }' | sort -t, -k2,2 > "$3"
