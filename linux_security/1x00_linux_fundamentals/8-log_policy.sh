#!/bin/bash
set -e

mkdir -p "${1:-/var/log/app}"
chown root:$2 "${1:-/var/log/app}"
chmod 2750 "${1:-/var/log/app}"

cat << LOGROTATE_EOF > /etc/logrotate.d/app
${1:-/var/log/app}/*.log {
    daily
    missingok
    rotate 7
    compress
    delaycompress
    notifempty
    create 0640 root $2
}
LOGROTATE_EOF
