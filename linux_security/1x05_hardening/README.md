# Linux Capstone: Hardening Automation

`harden.sh` turns a fresh Ubuntu 22.04 server into a secured bastion host and
enforces the internal policy STIG-2024. It is modular, idempotent and writes an
audit report that proves the real state of the system.

## Requirements

- Ubuntu 22.04 LTS, run as root (`sudo`). The script exits immediately otherwise.
- At least one user listed in `ALLOWED_SSH_USERS` with an SSH key in
  `~/.ssh/authorized_keys` (password login is disabled).
- Internet access for `apt` (updates and packages).

## Quick start

```bash
cd hardening
# 1. Review config/harden.cfg (port, users, DELETE_USERS, SSH_RELOAD)
# 2. List the accounts that rule I-03 would delete
awk -F: '$3 > 1000 && $3 <= 60000 {print $1}' /etc/passwd
# 3. Run (keep one SSH session open, SSH moves to SSH_PORT)
sudo ./harden.sh
# 4. Read the proof
cat audit_report.txt
```

The log is written to `/var/log/hardening.log`. The report is written to
`audit_report.txt` in the current directory.

## Project structure

| File | Role |
|---|---|
| `harden.sh` | Entry point: root check, configuration check, `log()`, loads the libraries, runs everything, builds the report |
| `config/harden.cfg` | Every value (ports, users, limits, paths, packages). No value is hardcoded in the logic |
| `lib/network.sh` | N-01, N-02, N-03: firewall policy file and kernel settings |
| `lib/ssh.sh` | S-01, S-02: sshd configuration, port, allowed users |
| `lib/identity.sh` | I-01 to I-04: passwords, lockout, user cleanup, root |
| `lib/system.sh` | H-01 to H-03: updates and packages, plus the audit report |

## Policy implemented

| Rule | Requirement | Implementation |
|---|---|---|
| N-01 | Default deny incoming, allow outgoing | `/etc/hardening/firewall.rules` is rewritten at each run |
| N-02 | Only SSH, HTTP, HTTPS | `ALLOW_TCP` lines built from `SSH_PORT`, `HTTP_PORT`, `HTTPS_PORT` |
| N-03 | No IP forwarding, ignore ping | Persisted in `/etc/sysctl.conf`, loaded, then read back from `/proc/sys` |
| S-01 | Key-only SSH | `PasswordAuthentication no`, `PubkeyAuthentication yes` |
| S-02 | No root login | `PermitRootLogin no` |
| I-01 | Strong passwords, max age 90 days | `pam_pwquality` (before `pam_unix`), `login.defs`, `chage` |
| I-02 | Lock after 5 failures | `pam_faillock` and `faillock.conf` |
| I-03 | Delete users with UID above 1000 outside sudo/wheel | `userdel -r`, only when `DELETE_USERS="yes"` |
| I-04 | Lock the root password | `passwd -l root` |
| H-01 | Update and upgrade | `apt-get` non-interactive, existing config files kept |
| H-02 | Remove telnet, ftp, netcat-traditional | Checked before and after removal (`tnftp` included) |
| H-03 | Install auditd and fail2ban | Installed, then enabled when systemd runs |

## How it works

- **Idempotent:** state is checked before each action, files are rewritten or
  their old lines replaced, never appended twice. Two runs give identical files.
- **Logged:** every action is written with a timestamp and a level
  (`[INFO]`, `[WARN]`, `[ERROR]`). The first line is `Hardening framework initialized`.
- **Fail-safe:** an empty or invalid configuration value stops the run before
  anything is modified. An invalid sshd configuration is rolled back (`sshd -t`).
- **Clean output:** noisy command output goes to `/var/log/hardening-apt.log`.

## Audit report

`audit_report.txt` reads the real state of the system (effective SSH settings,
listening port, PAM files, accounts, packages, live kernel values), not the
commands that ran. Any `[ERROR]` gives `COMPLIANCE STATUS: FAIL`, otherwise `PASS`.

## Safety choices

- Users in `ALLOWED_SSH_USERS` and the sudo caller are never deleted.
- Password authentication is only disabled if an allowed user has a key.
- Accounts with an old password date get a fresh date before the 90-day limit
  is applied, otherwise they would be locked out immediately.
- User deletion is irreversible: it includes the home folder.

## Rollback

If the login on the new SSH port fails, from the session kept open:

```bash
sed -i 's/^SSH_PORT=.*/SSH_PORT=22/' config/harden.cfg
sudo ./harden.sh
```

## Known limitations (lab environment)

- The firewall is not activated: the lab only asks for the policy file.
- `/proc/sys` is read-only, so kernel settings are persisted but not active.
  The report shows them as `[WARN]`.
- systemd is not running, so `auditd` and `fail2ban` are installed but not started.
