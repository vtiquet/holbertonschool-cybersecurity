#!/bin/bash
awk -F'"' '{ print $6 }' "$1" | sort | uniq -c | awk '$1 < 10 { sub(/^ *[0-9]+ +/, ""); print }'
