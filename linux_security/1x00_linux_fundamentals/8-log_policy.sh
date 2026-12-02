#!/bin/bash
set -e
set -- "${1:-/var/log/app}" "${2:-www-data}"

mkdir -p "$1"
chown root:$2 "$1"
chmod 2750 "$1"

cat << LOGROTATE_EOF > /etc/logrotate.d/app
$1/*.log {
    daily
    missingok
    rotate 7
    compress
    delaycompress
    notifempty
    create 0640 root $2
}
LOGROTATE_EOF
