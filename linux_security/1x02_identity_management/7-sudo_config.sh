#!/bin/bash
set -euo pipefail

target_user="${1:-junior}"
sudoers_file="/etc/sudoers.d/junior"
tmp_file="$(mktemp)"

cleanup() {
    rm -f "$tmp_file"
}
trap cleanup EXIT

cat << SUDOERS > "$tmp_file"
${target_user} ALL=(root) /usr/bin/systemctl restart apache2, /usr/bin/journalctl
SUDOERS

chmod 0440 "$tmp_file"
visudo -cf "$tmp_file"

cp "$tmp_file" "$sudoers_file"
chown root:root "$sudoers_file"
chmod 0440 "$sudoers_file"
visudo -c
