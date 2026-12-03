#!/bin/bash
input_file="${1:-/opt/hr/to_delete.txt}"

while IFS= read -r username || [ -n "$username" ]; do
    [ -z "$username" ] && continue
    if id "$username" >/dev/null 2>&1; then
        usermod -L "$username" >/dev/null 2>&1 || true
        echo "User $username locked"
    else
        echo "User $username not found"
    fi
done < "$input_file"
