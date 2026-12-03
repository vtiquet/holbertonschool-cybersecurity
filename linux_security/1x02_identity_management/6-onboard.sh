#!/bin/bash
set -euo pipefail

if [ "$#" -lt 2 ] || [ -z "$1" ] || [ -z "$2" ]; then
    echo "Usage: $0 <username> <ssh_public_key>" >&2
    exit 1
fi

username="$1"
pubkey="$2"

if ! id "$username" >/dev/null 2>&1; then
    useradd -m -s /bin/bash "$username"
fi

passwd -l "$username"

home_dir=$(getent passwd "$username" | cut -d: -f6)
ssh_dir="${home_dir}/.ssh"
auth_keys="${ssh_dir}/authorized_keys"

mkdir -p "$ssh_dir"
chmod 700 "$ssh_dir"

printf '%s\n' "$pubkey" >> "$auth_keys"
chmod 600 "$auth_keys"

chown -R "${username}:${username}" "$home_dir"
