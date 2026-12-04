# Identity & Access Management

Audit and hardening scripts for Linux user accounts, authentication and privilege controls. They are meant to be reusable on any Debian/Ubuntu-style system (tested on Ubuntu 22.04 and Kali Linux), not just on the lab machine.

Scenario: "The Identity Purge" - a security audit of `srv-legacy-01` found a ghost UID 0 account, service accounts with login shells, weak password hashes, root SSH login and no password policy.

## Requirements

- Ubuntu 22.04+, Kali Linux or ParrotOS
- Bash, awk, sed, grep, coreutils
- Root privileges (via `sudo`) for the scripts that read `/etc/shadow` or change system configuration
- `libpam-pwquality` (installed by `4-pw_policy.sh` if missing)

## Scripts

### Audit scripts (read-only)

| Script | What it does | Output |
|--------|--------------|--------|
| `0-audit_uid.sh` | Lists accounts in `/etc/passwd` with UID 0 other than `root` (backdoor accounts) | Usernames, nothing if clean |
| `1-audit_shells.sh` | Lists accounts with UID < 1000, excluding `root`, whose shell ends in `sh` or `bash` | Usernames |
| `2-audit_groups.sh` | Lists standard users (UID >= 1000) that are members of `disk`, `docker` or `shadow`, using real membership (`id -nG`) | `Username:GroupName` |
| `5-audit_crypto.sh` | Lists accounts in `/etc/shadow` whose password hash is MD5 (`$1$`) | Usernames (needs root) |

### Hardening scripts (change the system, run as root)

| Script | Arguments | What it does |
|--------|-----------|--------------|
| `3-harden_ssh.sh` | `[sshd_config path]` (default `/etc/ssh/sshd_config`) | Backs up the file, sets `PermitRootLogin no`, `PasswordAuthentication no`, `PubkeyAuthentication yes`, validates with `sshd -t`, then reloads SSH. Restores the backup if validation fails. |
| `4-pw_policy.sh` | `[package]` `[pam file]` (defaults `libpam-pwquality`, `/etc/pam.d/common-password`) | Installs `libpam-pwquality` if absent and enforces `minlen=12 minclass=3` in the PAM password stack. Safe to run several times. |
| `6-onboard.sh` | `<username>` `<ssh public key>` | Creates the user, locks the password (`passwd -l`), creates `~/.ssh` (700) and `authorized_keys` (600), and sets correct ownership. The user can only log in with the key. |
| `7-sudo_config.sh` | `[username]` (default `junior`) | Creates `/etc/sudoers.d/junior` (mode 440) allowing only `systemctl restart apache2` and `journalctl` as root, with password required. Validates with `visudo -cf` and `visudo -c`. |

## Usage

Audit scripts:

    ./0-audit_uid.sh
    ./1-audit_shells.sh
    ./2-audit_groups.sh
    sudo ./5-audit_crypto.sh

Hardening scripts:

    sudo ./3-harden_ssh.sh
    sudo ./4-pw_policy.sh
    sudo ./6-onboard.sh new-user "ssh-ed25519 AAAA... new-user@host"
    sudo ./7-sudo_config.sh junior

Deployment to a target machine:

    scp -i ~/.ssh/<key> *.sh student@<target-ip>:~/
    ssh -i ~/.ssh/<key> student@<target-ip>

**Safety:** when changing SSH configuration, keep a second SSH session open until you have confirmed that you can still log in.

## Files

- `N-*.sh` - the script for task N (scripts 0, 1 and 5 are exactly two lines; the others may span several lines)
- `N-flag.txt` - the flag file for task N, as required by the platform
- `README.md` - this file

## Security notes

- **Least privilege:** `7-sudo_config.sh` grants only two commands and keeps the password requirement. Be aware that `journalctl` run as root can open a pager, which can be used to spawn a shell. In production, restrict its arguments or set `SYSTEMD_PAGER=` / use `--no-pager`.
- **Passwordless onboarding:** `6-onboard.sh` never sets a password, so there is nothing to steal or email. Re-running it with the same key appends a duplicate line to `authorized_keys`.
- **Config path argument:** `3-harden_ssh.sh` edits whatever path it is given, so it should only be allowed to run as root from trusted callers.
- **Backups:** `3-harden_ssh.sh` and `4-pw_policy.sh` leave a `.bak` copy of the file they modify.
