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
mkdir -p "${home_dir}/.ssh"
chmod 700 "${home_dir}/.ssh"

printf '%s\n' "$pubkey" >> "${home_dir}/.ssh/authorized_keys"
chmod 600 "${home_dir}/.ssh/authorized_keys"

chown -R "${username}:${username}" "${home_dir}"
