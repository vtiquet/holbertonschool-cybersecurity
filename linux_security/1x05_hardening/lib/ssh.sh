#!/bin/bash
# SSH hardening functions. Sourced by harden.sh.

SSH_MARK_START="# BEGIN hardening"
SSH_MARK_END="# END hardening"

# Never disable passwords if nobody allowed can log in with a key.
has_ssh_key() {
    local user home
    for user in ${ALLOWED_SSH_USERS}; do
        home=$(getent passwd "${user}" | cut -d: -f6)
        [[ -n "${home}" && -s "${home}/.ssh/authorized_keys" ]] && return 0
    done
    return 1
}

# S-01, S-02, port and allowed users.
configure_sshd() {
    local file files=("${SSHD_CONFIG}") block
    if ! has_ssh_key; then
        log "S-01 No SSH key for: ${ALLOWED_SSH_USERS}. sshd not modified" ERROR
        return 1
    fi
    for file in "${SSHD_DROPIN_DIR}"/*.conf; do
        [[ -e "${file}" ]] && files+=("${file}")
    done
    for file in "${files[@]}"; do
        cp -p "${file}" "${file}.bak"
        # Drop our previous block, then neutralise conflicting lines.
        sed -i "/^${SSH_MARK_START}$/,/^${SSH_MARK_END}$/d" "${file}"
        sed -i -E 's/^[[:space:]]*(Port|PasswordAuthentication|PubkeyAuthentication|PermitRootLogin|KbdInteractiveAuthentication|AllowUsers)[[:space:]]/#&/I' "${file}"
    done
    # sshd keeps the FIRST value it reads, so the block goes at the top.
    block="${SSH_MARK_START}
Port ${SSH_PORT}
PubkeyAuthentication ${PUBKEY_AUTH}
PasswordAuthentication ${PASSWORD_AUTH}
KbdInteractiveAuthentication ${PASSWORD_AUTH}
PermitRootLogin ${PERMIT_ROOT_LOGIN}
AllowUsers ${ALLOWED_SSH_USERS}
${SSH_MARK_END}"
    printf '%s\n%s\n' "${block}" "$(cat "${SSHD_CONFIG}")" > "${SSHD_CONFIG}"

    mkdir -p /run/sshd
    if ! sshd -t -f "${SSHD_CONFIG}" >> "${APT_LOG_FILE}" 2>&1; then
        for file in "${files[@]}"; do
            cp -p "${file}.bak" "${file}"
        done
        log "S-01 Invalid sshd configuration, previous files restored" ERROR
        return 1
    fi
    log "S-01 Password authentication: ${PASSWORD_AUTH}, public key: ${PUBKEY_AUTH}"
    log "S-02 PermitRootLogin ${PERMIT_ROOT_LOGIN}"
    log "SSH port ${SSH_PORT}, allowed users: ${ALLOWED_SSH_USERS}"
}

# fail2ban must watch the port sshd really uses.
configure_fail2ban() {
    [[ -d "$(dirname "${FAIL2BAN_JAIL}")" ]] || return 0
    printf '[sshd]\nenabled = true\nport = %s\nmaxretry = %s\n' \
        "${SSH_PORT}" "${FAIL_LOCK_ATTEMPTS}" > "${FAIL2BAN_JAIL}"
    log "fail2ban sshd jail set on port ${SSH_PORT}"
}

reload_sshd() {
    if [[ "${SSH_RELOAD}" != "yes" ]]; then
        log "sshd not reloaded (SSH_RELOAD=no)" WARN
    elif [[ -d /run/systemd/system ]] && systemctl restart ssh; then
        log "sshd restarted"
    elif [[ -s "${SSHD_PID_FILE}" ]] && kill -HUP "$(cat "${SSHD_PID_FILE}")" 2>/dev/null; then
        log "sshd reloaded"
    else
        log "Could not reload sshd, configuration not active yet" WARN
    fi
}

harden_ssh() {
    configure_sshd || return 1
    configure_fail2ban
    reload_sshd
    sleep 1  # let sshd reopen its port before the audit
}
