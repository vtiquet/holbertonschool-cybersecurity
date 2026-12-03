#!/bin/bash
if [ -n "$1" ]; then
    input_file="$1"
else
    input_file="/opt/hr/to_delete.txt"
fi

while IFS= read -r username || [ -n "$username" ]; do
    [ -z "$username" ] && continue
    if id "$username" >/dev/null 2>&1; then
        usermod -L "$username" >/dev/null 2>&1 || true
        echo "User $username locked"
    else
        echo "User $username not found"
    fi
done < "$input_file"
