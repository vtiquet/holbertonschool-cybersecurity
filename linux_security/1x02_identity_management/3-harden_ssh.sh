#!/bin/bash
CONF="${1:-/etc/ssh/sshd_config}"
cp -p "$CONF" "$CONF.bak"
for opt in PermitRootLogin PasswordAuthentication PubkeyAuthentication; do
	sed -i -E "/^[[:space:]]*#?[[:space:]]*$opt[[:space:]]/d" "$CONF"
done
sed -i -e '1i PubkeyAuthentication yes' -e '1i PasswordAuthentication no' -e '1i PermitRootLogin no' "$CONF"
mkdir -p /run/sshd
if sshd -t -f "$CONF"; then
	systemctl reload ssh 2>/dev/null || systemctl reload sshd 2>/dev/null || service ssh reload 2>/dev/null || kill -HUP "$(cat /run/sshd.pid)"
else
	cp -p "$CONF.bak" "$CONF"
	echo "sshd -t failed, original configuration restored" >&2
	exit 1
fi
