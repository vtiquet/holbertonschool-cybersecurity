#!/bin/bash
c=$(date -d '30 minutes ago' +%s); grep sshd "$1" | while IFS= read -r l; do if [ "$(date -d "${l:0:15}" +%s)" -ge "$c" ]; then echo "$l"; fi; done
