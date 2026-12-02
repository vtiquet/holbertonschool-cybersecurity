#!/bin/bash
set -- "${1:-/etc/passwd}" && diff <(cut -d: -f1 "$1") <(cut -d: -f1 "$1" | sort)
