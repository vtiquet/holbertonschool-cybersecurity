#!/bin/bash
C="${1:-$(dirname "$0")/sentinel.conf}"; [ -f "$C" ] && [ -r "$C" ] || { echo "Error: config file $C missing or unreadable" >&2; exit 1; }; source "$C"; [ "${#SERVICES[@]}" -gt 0 ] && [ "${#FILES_TO_WATCH[@]}" -gt 0 ] || { echo "Error: SERVICES or FILES_TO_WATCH not defined" >&2; exit 1; }
