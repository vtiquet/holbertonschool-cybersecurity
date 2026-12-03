#!/bin/bash
CONF="${2:-/etc/pam.d/common-password}"
dpkg -s "${1:-libpam-pwquality}" >/dev/null 2>&1 || apt-get install -y ${1:-libpam-pwquality}
cp -p "$CONF" "$CONF.bak"
if grep -q '^password.*pam_pwquality\.so' "$CONF"; then
	sed -i -E '/^password.*pam_pwquality\.so/{s/ (minlen|minclass)=[^ ]*//g;s/$/ minlen=12 minclass=3/}' "$CONF"
else
	sed -i '/^password.*pam_unix\.so/i password requisite pam_pwquality.so retry=3 minlen=12 minclass=3' "$CONF"
fi
