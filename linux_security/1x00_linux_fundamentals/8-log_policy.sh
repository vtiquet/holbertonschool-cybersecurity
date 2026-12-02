#!/bin/bash
set -e

LOG_DIR="${1:-/var/log/app}"
LOG_GROUP="${2:-www-data}"

mkdir -p "${LOG_DIR}"
chown "root:${LOG_GROUP}" "${LOG_DIR}"
chmod 2750 "${LOG_DIR}"

cat << LOGROTATE_EOF > /etc/logrotate.d/app
${LOG_DIR}/*.log {
    daily
    missingok
    rotate 7
    compress
    delaycompress
    notifempty
    create 0640 root ${LOG_GROUP}
}
LOGROTATE_EOF
