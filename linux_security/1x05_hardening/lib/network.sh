#!/bin/bash
# Network hardening functions. Sourced by harden.sh.

# N-01, N-02: the file is rewritten each run, so it never grows.
write_firewall_policy() {
    mkdir -p "$(dirname "${FIREWALL_RULES_FILE}")"
    {
        echo "DEFAULT_INPUT=${DEFAULT_INPUT}"
        echo "DEFAULT_OUTPUT=${DEFAULT_OUTPUT}"
        echo "ALLOW_TCP=${SSH_PORT}"
        if [[ "${ALLOW_HTTP}" == "yes" ]]; then echo "ALLOW_TCP=${HTTP_PORT}"; fi
        if [[ "${ALLOW_HTTPS}" == "yes" ]]; then echo "ALLOW_TCP=${HTTPS_PORT}"; fi
    } > "${FIREWALL_RULES_FILE}"
    log "N-01 Firewall policy written to ${FIREWALL_RULES_FILE}"
    log "N-02 Allowed TCP ports: $(sed -n 's/^ALLOW_TCP=//p' "${FIREWALL_RULES_FILE}" | paste -sd ' ')"
}

# N-03: persist first, then load the file so it is active now.
harden_kernel() {
    local setting
    touch "${SYSCTL_FILE}"
    backup_once "${SYSCTL_FILE}"
    for setting in "net.ipv4.ip_forward=${IPV4_FORWARD}" \
            "net.ipv6.conf.all.forwarding=${IPV6_FORWARD}" \
            "net.ipv4.icmp_echo_ignore_all=${ICMP_ECHO_IGNORE}"; do
        set_option "${SYSCTL_FILE}" "${setting%%=*}" "${setting}"
        log "N-03 Persisted: ${setting}"
    done
    if sysctl -p "${SYSCTL_FILE}" >> "${APT_LOG_FILE}" 2>&1; then
        log "N-03 Kernel settings loaded"
    else
        log "N-03 Settings persisted but not all loaded, see ${APT_LOG_FILE}" WARN
    fi
}

harden_network() {
    write_firewall_policy
    harden_kernel
}
