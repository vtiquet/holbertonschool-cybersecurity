#!/bin/bash
# Main entry point of the hardening framework.
set -uo pipefail

# Fail-safe: nothing happens without root.
if [[ "${EUID}" -ne 0 ]]; then
    echo "[ERROR] This script must be run as root." >&2
    exit 1
fi

# Absolute path of the project, so it works from any directory.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=config/harden.cfg
source "${SCRIPT_DIR}/config/harden.cfg" || exit 1

# Usage: log "message" [INFO|WARN|ERROR]
log() {
    local message="$1"
    local level="${2:-INFO}"
    printf '%s [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "${level}" "${message}" >> "${LOG_FILE}"
}

log "Hardening framework initialized"

fail() {
    log "$1" ERROR
    echo "[ERROR] $1" >&2
    exit 1
}

# A missing or wrong value must stop the run BEFORE anything is modified.
while read -r name; do
    [[ -n "${!name:-}" ]] || fail "Empty configuration value: ${name}"
done < <(sed -n 's/^\([A-Z0-9_]*\)=.*/\1/p' "${SCRIPT_DIR}/config/harden.cfg")
for name in SSH_PORT HTTP_PORT HTTPS_PORT PASS_MIN_LEN PASS_MAX_DAYS FAIL_LOCK_ATTEMPTS; do
    [[ "${!name:-}" =~ ^[1-9][0-9]*$ ]] || fail "Not a positive number: ${name}"
done
(( SSH_PORT <= 65535 )) || fail "SSH_PORT out of range: ${SSH_PORT}"

for library in network ssh identity system; do
    if ! source "${SCRIPT_DIR}/lib/${library}.sh"; then
        log "Cannot load library: ${library}" ERROR
        echo "[ERROR] Cannot load library: ${library}" >&2
        exit 1
    fi
    log "Library loaded: ${library}"
done

main() {
    harden_system
    harden_identity
    harden_ssh
    harden_network
    generate_report
}

main "$@"
