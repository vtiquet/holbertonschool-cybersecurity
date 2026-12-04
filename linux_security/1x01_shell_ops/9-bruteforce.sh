#!/bin/bash
awk '/Failed password/ { for (i = 1; i <= NF; i++) if ($i == "from") c[$(i+1)]++ } END { for (ip in c) print c[ip], ip }' "${1:-/var/log/analysis/auth.log}" | sort -k1,1nr -k2,2
