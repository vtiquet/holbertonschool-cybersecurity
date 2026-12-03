#!/bin/bash
host="${1:-localhost}"

until nc -z "$host" 80; do
    echo "Waiting..."
    sleep 1
done

echo "Service UP!"
