#!/bin/bash
host="${1:-localhost}"
until (exec 3<>"/dev/tcp/$host/80") 2>/dev/null; do
    echo "Waiting..."
    sleep 1
done
exec 3>&- 3<&-
echo "Service UP!"
