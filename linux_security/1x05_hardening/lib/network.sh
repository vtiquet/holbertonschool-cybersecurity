#!/bin/bash
# Network hardening functions. Sourced by harden.sh.

# Expected content of the policy file, built from the configuration only.
firewall_policy() {
    echo "DEFAULT_INPUT=${DEFAULT_INPUT}"
    echo "DEFAULT_OUTPUT=${DEFAULT_OUTPUT}"
    echo "ALLOW_TCP=${SSH_PORT}"
    if [[ "${ALLOW_HTTP}" == "yes" ]]; then echo "ALLOW_TCP=${HTTP_PORT}"; fi
    if [[ "${ALLOW_HTTPS}" == "yes" ]]; then echo "ALLOW_TCP=${HTTPS_PORT}"; fi
}

# N-01, N-02: the file is rewritten each run, so it never grows.
write_firewall_policy() {
    mkdir -p "$(dirname "${FIREWALL_RULES_FILE}")"
    firewall_policy > "${FIREWALL_RULES_FILE}"
    log "N-01 Firewall policy written to ${FIREWALL_RULES_FILE}"
    log "N-02 Allowed TCP ports: $(sed -n 's/^ALLOW_TCP=//p' "${FIREWALL_RULES_FILE}" | paste -sd ' ')"
}

kernel_settings() {
    echo "net.ipv4.ip_forward=${IPV4_FORWARD}"
    echo "net.ipv6.conf.all.forwarding=${IPV6_FORWARD}"
    echo "net.ipv4.icmp_echo_ignore_all=${ICMP_ECHO_IGNORE}"
}

# Value the running kernel really uses.
kernel_value() {
    cat "${PROC_SYS}/${1//.//}" 2>/dev/null
}

# N-03: persist, load, then read back: sysctl can succeed without applying.
harden_kernel() {
    local setting key
    touch "${SYSCTL_FILE}"
    backup_once "${SYSCTL_FILE}"
    for setting in $(kernel_settings); do
        set_option "${SYSCTL_FILE}" "${setting%%=*}" "${setting}"
        log "N-03 Persisted: ${setting}"
    done
    sysctl -p "${SYSCTL_FILE}" >> "${APT_LOG_FILE}" 2>&1
    for setting in $(kernel_settings); do
        key="${setting%%=*}"
        if [[ "$(kernel_value "${key}")" == "${setting#*=}" ]]; then
            log "N-03 Active: ${setting}"
        else
            log "N-03 Persisted but NOT active: ${setting}" WARN
        fi
    done
}

harden_network() {
    write_firewall_policy
    harden_kernel
}
