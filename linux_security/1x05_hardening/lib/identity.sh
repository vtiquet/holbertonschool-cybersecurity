#!/bin/bash
# User and password functions. Sourced by harden.sh.

# Remove every active line for a key, then write it once: never duplicates.
# Usage: set_option file key "full line"
set_option() {
    sed -i -E "/^[[:space:]]*$2([[:space:]=]|$)/d" "$1"
    echo "$3" >> "$1"
}

# Keep one copy of the original file.
backup_once() {
    [[ -e "$1.orig" ]] || cp -p "$1" "$1.orig"
}

# I-01
set_password_policy() {
    local package rule
    for package in ${IDENTITY_PACKAGES}; do
        if ! is_installed "${package}" && ! apt_run install "${package}"; then
            log "I-01 Could not install ${package}, password policy skipped" ERROR
            return 1
        fi
    done

    backup_once "${COMMON_PASSWORD}"
    rule="password requisite pam_pwquality.so retry=${PASS_RETRY} minlen=${PASS_MIN_LEN}"
    rule+=" ucredit=-1 lcredit=-1 dcredit=-1 ocredit=-1 enforce_for_root"
    # pwquality must be checked BEFORE pam_unix saves the password.
    sed -i '/pam_pwquality\.so/d' "${COMMON_PASSWORD}"
    sed -i "0,/^password.*pam_unix\.so/s/^password.*pam_unix\.so/${rule}\n&/" "${COMMON_PASSWORD}"
    if grep -q 'pam_pwquality\.so' "${COMMON_PASSWORD}"; then
        log "I-01 Password complexity enforced, minimum length ${PASS_MIN_LEN}"
    else
        log "I-01 pam_unix line not found in ${COMMON_PASSWORD}" ERROR
    fi

    set_option "${LOGIN_DEFS}" PASS_MAX_DAYS "PASS_MAX_DAYS ${PASS_MAX_DAYS}"
    set_option "${LOGIN_DEFS}" PASS_MIN_LEN "PASS_MIN_LEN ${PASS_MIN_LEN}"
    log "I-01 Defaults for new accounts set in ${LOGIN_DEFS}"
}

# I-01: login.defs only affects new accounts, chage covers existing ones.
set_password_age() {
    local user last today
    today=$(( $(date +%s) / 86400 ))
    for user in root $(awk -F: -v min="${UID_THRESHOLD}" -v max="${UID_MAX}" \
            '$3 >= min && $3 <= max {print $1}' /etc/passwd); do
        last=$(awk -F: -v u="${user}" '$1 == u {print $3}' /etc/shadow)
        # An already expired password would block the account: restart its clock.
        if [[ -n "${last}" ]] && (( today - last > PASS_MAX_DAYS )); then
            if ! chage -d "$(date +%F)" "${user}"; then
                log "I-01 ${user}: could not reset password date, max age skipped" ERROR
                continue
            fi
            log "I-01 ${user}: old password date reset to today, change it soon" WARN
        fi
        if chage -M "${PASS_MAX_DAYS}" "${user}"; then
            log "I-01 ${user}: password max age ${PASS_MAX_DAYS} days"
        else
            log "I-01 ${user}: could not set max age" ERROR
        fi
    done
}

# I-02
set_lockout() {
    set_option "${FAILLOCK_CONF}" deny "deny = ${FAIL_LOCK_ATTEMPTS}"

    if ! grep -qE '^auth.*pam_unix\.so' "${COMMON_AUTH}"; then
        log "I-02 pam_unix line not found in ${COMMON_AUTH}, not modified" ERROR
        return 1
    fi
    backup_once "${COMMON_AUTH}"
    backup_once "${COMMON_ACCOUNT}"
    # Order: preauth, pam_unix, authfail, authsucc.
    if ! grep -q 'pam_faillock\.so' "${COMMON_AUTH}"; then
        sed -i -E '/^auth.*pam_unix\.so/{
s/success=[0-9]+/success=1/
i auth required pam_faillock.so preauth
a auth [default=die] pam_faillock.so authfail\nauth sufficient pam_faillock.so authsucc
}' "${COMMON_AUTH}"
    fi
    grep -q 'pam_faillock\.so' "${COMMON_ACCOUNT}" ||
        echo "account required pam_faillock.so" >> "${COMMON_ACCOUNT}"
    log "I-02 Accounts lock after ${FAIL_LOCK_ATTEMPTS} failed attempts"
}

# Allowed SSH users and the person running sudo are never deleted.
is_protected() {
    local allowed
    for allowed in ${ALLOWED_SSH_USERS} ${SUDO_USER:-}; do
        [[ "$1" == "${allowed}" ]] && return 0
    done
    return 1
}

# Accounts above the threshold that belong to no admin group.
unauthorized_users() {
    local user group is_admin
    for user in $(awk -F: -v min="${UID_THRESHOLD}" -v max="${UID_MAX}" \
            '$3 > min && $3 <= max {print $1}' /etc/passwd); do
        is_admin="no"
        for group in ${ADMIN_GROUPS}; do
            id -nG "${user}" | tr ' ' '\n' | grep -qx "${group}" && is_admin="yes"
        done
        [[ "${is_admin}" == "no" ]] && ! is_protected "${user}" && echo "${user}"
    done
}

# I-03
cleanup_users() {
    local user
    for user in $(unauthorized_users); do
        if [[ "${DELETE_USERS}" != "yes" ]]; then
            log "I-03 Would delete: ${user} (DELETE_USERS=no)" WARN
        elif userdel -r "${user}" >> "${APT_LOG_FILE}" 2>&1; then
            log "I-03 Deleted user: ${user}"
        else
            log "I-03 Problem while deleting ${user}, see ${APT_LOG_FILE}" ERROR
        fi
    done
}

# I-04
lock_root() {
    if passwd -l root >> "${APT_LOG_FILE}" 2>&1; then
        log "I-04 Root password locked"
    else
        log "I-04 Could not lock root password" ERROR
    fi
}

harden_identity() {
    set_password_policy
    set_password_age
    set_lockout
    cleanup_users
    lock_root
}
