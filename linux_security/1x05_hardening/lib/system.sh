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

harden_system() {
    update_system
    remove_packages
    install_packages
    enable_services
}
