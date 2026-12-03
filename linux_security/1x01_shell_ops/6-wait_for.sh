#!/bin/bash
host="${1:-localhost}"
until timeout 1 bash -c "echo > /dev/tcp/$host/80" 2>/dev/null; do
    echo "Waiting..."
    sleep 1
done
echo "Service UP!"
