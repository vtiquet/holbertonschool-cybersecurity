#!/bin/bash
set -e

TARGET_USER="${1:-auditor}"
WRAPPER="/usr/local/bin/audit-read-secret"
SUDOERS_FILE="/etc/sudoers.d/audit-gateway-${TARGET_USER}"

cat << 'WRAPPER_EOF' > "${WRAPPER}"
#!/bin/bash
cat /var/www/html/secret_config.php
WRAPPER_EOF

chown root:root "${WRAPPER}"
chmod 0755 "${WRAPPER}"

printf '%s ALL=(root) NOPASSWD: %s\n' "${TARGET_USER}" "${WRAPPER}" > "${SUDOERS_FILE}"
chmod 0440 "${SUDOERS_FILE}"
visudo -cf "${SUDOERS_FILE}"
