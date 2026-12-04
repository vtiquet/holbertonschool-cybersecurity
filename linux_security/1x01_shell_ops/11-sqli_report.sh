#!/bin/bash
grep -iF "$2" "$1" | awk '{ print substr($4, 2) " " substr($5, 1, length($5) - 1) "," $1 }' | sort -t, -k2,2 > "$3"
