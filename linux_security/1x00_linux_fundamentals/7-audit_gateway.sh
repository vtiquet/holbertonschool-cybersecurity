#!/bin/bash
set -e

WRAPPER="/usr/local/bin/audit-read-secret"
SUDOERS_FILE="/etc/sudoers.d/audit-gateway-$1"

cat << 'WRAPPER_EOF' > "${WRAPPER}"
#!/bin/bash
cat /var/www/html/secret_config.php
WRAPPER_EOF

chown root:root "${WRAPPER}"
chmod 0755 "${WRAPPER}"

cat << 'SUDO_EOF' > "${SUDOERS_FILE}"
$1 ALL=(root) NOPASSWD: /usr/local/bin/audit-read-secret
SUDO_EOF

chmod 0440 "${SUDOERS_FILE}"
visudo -cf "${SUDOERS_FILE}"
