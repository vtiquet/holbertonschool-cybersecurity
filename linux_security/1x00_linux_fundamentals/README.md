# Linux Fundamentals

Small Bash tools for everyday Linux security work: finding files and secrets, spotting SUID binaries, setting up shared directories, delegating a single privileged action through sudo, and enforcing a log policy without ACLs.

## Requirements

- Ubuntu 22.04+, Kali Linux or ParrotOS
- Bash, coreutils, findutils, grep, awk
- `chattr` (e2fsprogs), `sudo`/`visudo`, `logrotate`
- Root privileges for scripts 5, 6, 7 and 8

## Scripts

| Script | Arguments | What it does |
|--------|-----------|--------------|
| `0-its_me.sh` | none | Prints the current user name (`whoami`). |
| `1-find_complex.sh` | `<dir>` | Lists regular files in `<dir>` that are larger than 1 MB, not named `*.gz`, and modified in the last 7 days. Errors are hidden. |
| `2-grep_secrets.sh` | `<dir>` | Recursively lists the files (names only) that contain the literal string `password =`. |
| `3-stats.sh` | `<dir>` | Prints the file owner who owns the most regular files under `<dir>`, with the count (for example `42 root`). |
| `4-suid_hunter.sh` | `<dir>` | Lists regular files under `<dir>` that have the SUID bit set (`-perm -4000`). |
| `5-unlock.sh` | `<file>` | Removes the immutable attribute (`chattr -i`) from the file, then deletes it. Needs root. |
| `6-setup_shared.sh` | `<dir> <group>` | Creates the directory, sets its group, and applies mode `3770` (SGID + sticky, no access for others). Needs root. |
| `7-audit_gateway.sh` | `<user>` | Installs a root-owned wrapper `/usr/local/bin/audit-read-secret` that only prints `/var/www/html/secret_config.php`, and creates `/etc/sudoers.d/audit-gateway-<user>` so that user can run only that wrapper as root without a password. The sudoers file is mode 0440 and validated with `visudo -cf`. Needs root. |
| `8-log_policy.sh` | `[dir] [group]` (defaults `/var/log/app`, `www-data`) | Creates the log directory owned by `root:<group>` with mode `2750`, and installs `/etc/logrotate.d/app` (daily, keep 7, compressed) that recreates logs as `root:<group>` with mode `0640`. Needs root. |

Scripts 0 to 6 are two-line scripts (shebang plus one command). Scripts 7 and 8 span several lines.

## Usage

    ./0-its_me.sh
    ./1-find_complex.sh /var/log
    ./2-grep_secrets.sh /var/www
    ./3-stats.sh /home
    ./4-suid_hunter.sh /usr/bin
    sudo ./5-unlock.sh /path/to/locked_file
    sudo ./6-setup_shared.sh /srv/shared devs
    sudo ./7-audit_gateway.sh auditor
    sudo ./8-log_policy.sh /var/log/app www-data

## Files

- `N-*.sh` - the script for task N
- `N-flag.txt` - the flag file for task N, as required by the platform
- `README.md` - this file

## Security notes

- **Least privilege (task 7):** the user gets one fixed command, not a shell. The wrapper takes no input and is owned by root (0755), so it cannot be abused to read other files.
- **Special bits (task 6):** SGID makes new files inherit the group, the sticky bit stops users from deleting each other's files, and `0` for others keeps the directory private.
- **Log policy without ACLs (task 8):** the combination of group ownership, SGID `2750` and logrotate `create 0640 root <group>` keeps logs readable by the service group even when root creates them.
- **Limitations:** `8-log_policy.sh` uses `$1` unquoted in `chmod`, so paths containing spaces are not supported. `5-unlock.sh` deletes without confirmation.

## Concepts covered

- **Permissions:** r/w/x for owner, group and others. The kernel applies only the first matching class (owner, then group, then others).
- **Directory x bit:** without `x` on a directory you cannot `cd` into it, nor list or reach its files.
- **chmod 777:** lets any account or compromised service modify or run the file, even on a private server.
- **Special bits:** SUID (4) runs a file as its owner, SGID (2) makes new files inherit the directory's group, the sticky bit (1) stops users deleting each other's files (for example in `/tmp`).
- **SUID risks:** SUID on an editor such as vim gives a root shell. The kernel ignores SUID on interpreted scripts.
- **Deleted but open files:** `rm` does not free disk space while a process holds the file open. Find it with `lsof +L1` or `/proc/*/fd`.
