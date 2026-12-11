# Linux Capstone: Hardening Automation

Modular Bash tool that hardens an Ubuntu 22.04 server (STIG-2024).

## Usage

    sudo ./harden.sh

## Structure

- `harden.sh`: entry point, root check, logging, module loading
- `config/harden.cfg`: all configurable values
- `lib/network.sh`: network hardening
- `lib/ssh.sh`: SSH hardening
- `lib/identity.sh`: users and passwords
- `lib/system.sh`: packages and system

## Audit report

Each run writes `audit_report.txt` in the current directory. It reads the
real state of the system and ends with PASS or FAIL.

## Logging

Actions are written with timestamps to `/var/log/hardening.log`.
