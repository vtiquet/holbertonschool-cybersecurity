#!/bin/bash
# System hardening functions. Sourced by harden.sh.

# apt-get that never asks questions and keeps existing config files.
apt_run() {
    DEBIAN_FRONTEND=noninteractive apt-get -y \
        -o Dpkg::Options::=--force-confdef \
        -o Dpkg::Options::=--force-confold \
        "$@" >> "${APT_LOG_FILE}" 2>&1
}

is_installed() {
    dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q 'install ok installed'
}

# H-01
update_system() {
    if apt_run -o APT::Update::Error-Mode=any update; then
        log "H-01 Package lists updated"
    else
        log "H-01 Package list update failed, see ${APT_LOG_FILE}" WARN
    fi
    if apt_run upgrade; then
        log "H-01 Packages upgraded"
    else
        log "H-01 Package upgrade failed, see ${APT_LOG_FILE}" ERROR
    fi
}

# H-02
remove_packages() {
    local package
    for package in ${PACKAGES_REMOVE}; do
        if ! is_installed "${package}"; then
            log "H-02 Already absent: ${package}"
        elif apt_run remove "${package}" && ! is_installed "${package}"; then
            log "H-02 Removed: ${package}"
        else
            log "H-02 Could not remove: ${package}" ERROR
        fi
    done
}

# H-03
install_packages() {
    local package
    for package in ${PACKAGES_INSTALL}; do
        if is_installed "${package}"; then
            log "H-03 Already installed: ${package}"
        elif apt_run install "${package}" && is_installed "${package}"; then
            log "H-03 Installed: ${package}"
        else
            log "H-03 Could not install: ${package}" ERROR
        fi
    done
}

# H-03: an installed tool that does not run protects nothing.
enable_services() {
    local service
    if [[ ! -d /run/systemd/system ]]; then
        log "H-03 systemd not running, services not started: ${SERVICES_ENABLE}" WARN
        return 0
    fi
    for service in ${SERVICES_ENABLE}; do
        if systemctl enable --now "${service}" >> "${APT_LOG_FILE}" 2>&1; then
            log "H-03 Service enabled: ${service}"
        else
            log "H-03 Could not enable service: ${service}" WARN
        fi
    done
}

report_line() {
    echo "[$1] $2"
}

# Usage: check "success text" "failure text" command...
check() {
    local ok="$1" ko="$2"
    shift 2
    if "$@" >/dev/null 2>&1; then
        report_line INFO "${ok}"
    else
        report_line ERROR "${ko}"
    fi
}

sshd_has() {
    local effective
    # Captured first: with pipefail, "sshd -T | grep -q" can fail on a match.
    effective=$(sshd -T -f "${SSHD_CONFIG}" 2>/dev/null)
    grep -qix "$1 $2" <<< "${effective}"
}

port_listening() {
    local hex
    hex=$(printf '%04X' "$1")
    # shellcheck disable=SC2086
    { cat ${PROC_NET_TCP} 2>/dev/null || true; } |
        awk -v p=":${hex}$" '$4 == "0A" && $2 ~ p {found = 1} END {exit !found}'
}

root_locked() {
    [[ "$(passwd -S root | awk '{print $2}')" == "L" ]]
}

pwquality_first() {
    awk -v len="minlen=${PASS_MIN_LEN}" '
        /^password.*pam_pwquality/ && index($0, len) {q = NR}
        /^password.*pam_unix/ {u = NR}
        END {exit !(q && u && q < u)}' "${COMMON_PASSWORD}"
}

firewall_matches() {
    diff -q <(firewall_policy) "${FIREWALL_RULES_FILE}"
}

existing_max_age() {
    awk -F: -v max="${PASS_MAX_DAYS}" -v low="${UID_THRESHOLD}" -v high="${UID_MAX}" '
        NR == FNR {if ($1 == "root" || ($3 >= low && $3 <= high)) human[$1] = 1; next}
        ($1 in human) && $5 != max {bad = 1}
        END {exit bad}' /etc/passwd /etc/shadow
}

# Every line below is read from the system, not from what the script ran.
audit_checks() {
    local package setting deleted count remaining ports

    check "SSH configured on port ${SSH_PORT}." "SSH port is not ${SSH_PORT}." \
        sshd_has port "${SSH_PORT}"
    check "sshd is listening on port ${SSH_PORT}." "Nothing listens on port ${SSH_PORT}." \
        port_listening "${SSH_PORT}"
    check "SSH password authentication: ${PASSWORD_AUTH}." "SSH password authentication not enforced." \
        sshd_has passwordauthentication "${PASSWORD_AUTH}"
    check "SSH public key authentication: ${PUBKEY_AUTH}." "SSH public key setting not enforced." \
        sshd_has pubkeyauthentication "${PUBKEY_AUTH}"
    check "SSH root login: ${PERMIT_ROOT_LOGIN}." "SSH root login not enforced." \
        sshd_has permitrootlogin "${PERMIT_ROOT_LOGIN}"

    for setting in ${ALLOWED_SSH_USERS}; do
        check "SSH access allowed for: ${setting}." "AllowUsers missing: ${setting}." \
            sshd_has allowusers "${setting}"
    done
    check "SSH keyboard-interactive authentication: ${PASSWORD_AUTH}." "Keyboard-interactive not enforced." \
        sshd_has kbdinteractiveauthentication "${PASSWORD_AUTH}"

    ports=$(sed -n 's/^ALLOW_TCP=//p' "${FIREWALL_RULES_FILE}" 2>/dev/null | paste -sd ' ')
    check "Firewall policy ${FIREWALL_RULES_FILE}: ports ${ports} ALLOWED." "Firewall policy missing or different from the configuration." \
        firewall_matches
    report_line WARN "Firewall service not activated (policy file only, as required by the lab)."

    for setting in $(kernel_settings); do
        if ! grep -qx "${setting}" "${SYSCTL_FILE}"; then
            report_line ERROR "Not persisted: ${setting}."
        elif [[ "$(kernel_value "${setting%%=*}")" == "${setting#*=}" ]]; then
            report_line INFO "Kernel ${setting}: persisted and active."
        else
            report_line WARN "Kernel ${setting}: persisted but NOT active."
        fi
    done

    check "Password complexity, minimum length ${PASS_MIN_LEN}." "Password complexity not enforced." \
        pwquality_first
    check "Password max age ${PASS_MAX_DAYS} days for new accounts." "PASS_MAX_DAYS not set." \
        grep -qx "PASS_MAX_DAYS ${PASS_MAX_DAYS}" "${LOGIN_DEFS}"
    check "Lockout after ${FAIL_LOCK_ATTEMPTS} failures." "Lockout not configured." \
        grep -qx "deny = ${FAIL_LOCK_ATTEMPTS}" "${FAILLOCK_CONF}"
    check "pam_faillock active in PAM." "pam_faillock missing from PAM." \
        grep -q '^auth.*pam_faillock.so authfail' "${COMMON_AUTH}"
    check "Password max age applied to existing accounts." "An existing account has no ${PASS_MAX_DAYS} days limit." \
        existing_max_age
    check "pam_faillock account rule present." "pam_faillock account rule missing." \
        grep -q '^account.*pam_faillock.so' "${COMMON_ACCOUNT}"
    check "Root password locked." "Root password not locked." root_locked

    deleted=$(sed -n 's/.*I-03 Deleted user: //p' "${LOG_FILE}" | sort -u)
    count=$(echo "${deleted}" | grep -c .)
    report_line INFO "${count} unauthorized users removed: $(echo "${deleted}" | paste -sd ' ')"
    remaining=$(unauthorized_users | paste -sd ' ')
    if [[ -z "${remaining}" ]]; then
        report_line INFO "No unauthorized user left."
    else
        report_line ERROR "Unauthorized users still present: ${remaining}"
    fi

    for package in ${PACKAGES_INSTALL}; do
        check "Installed: ${package}." "Not installed: ${package}." is_installed "${package}"
    done
    for package in ${PACKAGES_REMOVE}; do
        if is_installed "${package}"; then
            report_line ERROR "Still installed: ${package}."
        else
            report_line INFO "Absent: ${package}."
        fi
    done
    count=$(apt-get -s upgrade 2>/dev/null | grep -c '^Inst')
    if [[ "${count}" -eq 0 ]]; then
        report_line INFO "No pending package upgrade."
    else
        report_line WARN "${count} package upgrades still pending."
    fi
}

generate_report() {
    local body run status="PASS" line="==============================================="
    body=$(audit_checks)
    # Warnings and errors logged during this run only.
    run=$(awk '/Hardening framework initialized/ {buf = ""} {buf = buf $0 "\n"} END {printf "%s", buf}' "${LOG_FILE}" |
        sed -n -E 's/^[0-9-]+ [0-9:]+ (\[(WARN|ERROR)\])/\1/p')
    grep -q '^\[ERROR\]' <<< "${body}"$'\n'"${run}" && status="FAIL"
    {
        echo "${line}"
        echo "HARDENING AUDIT REPORT - $(date '+%Y-%m-%d %H:%M:%S')"
        echo "${line}"
        echo "${body}"
        if [[ -n "${run}" ]]; then
            echo "--- Warnings and errors during this run ---"
            echo "${run}"
        fi
        echo "${line}"
        echo "COMPLIANCE STATUS: ${status}"
        echo "${line}"
    } > "${REPORT_FILE}"
    chmod 644 "${REPORT_FILE}"
    log "Audit report written to ${REPORT_FILE}: ${status}"
}

harden_system() {
    update_system
    remove_packages
    install_packages
    enable_services
}
