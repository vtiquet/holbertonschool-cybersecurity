#!/bin/bash
grep "Failed password" "${1:-/var/log/analysis/auth.log}" | awk '{ for (i = 1; i <= NF; i++) if ($i == "from") print $(i+1) }' | sort | uniq -c | sort -k1,1nr -k2,2 | awk '{ print $1, $2 }'
