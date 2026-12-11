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
