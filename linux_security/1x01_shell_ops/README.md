# Shell Operations

Bash scripts for everyday shell operations: redirections, comparisons, safe mass renaming, log anonymization, file filtering, account clean-up, waiting for a service, and log rotation.

## Requirements

- Ubuntu 22.04+, Kali Linux or ParrotOS
- Bash, coreutils, findutils, sed, awk, diff, gzip
- `nc` (netcat) for `6-wait_for.sh`
- Root privileges for `5-cleanup.sh`

## Scripts

| Script | Arguments | What it does |
|--------|-----------|--------------|
| `0-logging.sh` | `[log file]` (default `execution.log`) | Redirects all output (stdout and stderr) of the script into the log file, then writes a start message, a work message and an error message. All three end up in the file, which is overwritten each run. |
| `1-compare.sh` | `[file]` (default `/etc/passwd`) | Compares the usernames (first field) in file order with the same list sorted. No output means they are already sorted. |
| `2-mass_rename.sh` | `[dir]` (default `.`) | Renames every `*.log` file in the directory (no recursion) to `*.log.old`. Handles names with spaces. |
| `3-anonymize.sh` | `<file>` | Prints the file with every IPv4 address replaced by `[REDACTED_IP]`. The original file is not modified. |
| `4-heavy_files.sh` | `[dir]` (default `.`) | Prints the names of regular files larger than 1024 bytes. |
| `5-cleanup.sh` | `[file]` (default `/opt/hr/to_delete.txt`) | Reads one username per line. Existing accounts are locked (`usermod -L`) and reported as `User X locked`, others as `User X not found`. Blank lines are skipped. Needs root. |
| `6-wait_for.sh` | `[host]` (default `localhost`) | Checks TCP port 80 with `nc -z` every second, printing `Waiting...` until it is open, then prints `Service UP!`. |
| `7-rotate.sh` | `<dir>` | Exits with status 1 if `<dir>` does not exist. Otherwise creates `<dir>/backups`, compresses every `*.log` file larger than 1024 bytes with gzip and moves it into `backups`. Smaller files are skipped with a message. |

Scripts 0 to 4 are two-line scripts (shebang plus one command). Scripts 5, 6 and 7 span several lines.

## Usage

    ./0-logging.sh run.log
    ./1-compare.sh /etc/passwd
    ./2-mass_rename.sh /var/log/app
    ./3-anonymize.sh access.log
    ./4-heavy_files.sh /var/log
    sudo ./5-cleanup.sh users_to_lock.txt
    ./6-wait_for.sh localhost
    ./7-rotate.sh /var/log/app

## Files

- `N-*.sh` - the script for task N
- `N-flag.txt` - the flag file for task N, as required by the platform
- `README.md` - this file

## Notes and limitations

- `5-cleanup.sh` locks accounts instead of deleting them, which keeps the user's data for investigation.
- `4-heavy_files.sh` parses `ls -l`, so file names containing spaces are cut at the first space.
- `3-anonymize.sh` only matches valid IPv4 addresses (each octet 0 to 255).
- `7-rotate.sh` ignores directories without `*.log` files.

## Concepts covered

- **grep vs awk:** grep finds lines matching a pattern; awk processes fields and does calculations such as summing a column.
- **Pipes:** `cat file | grep x` and `grep x file` give the same output, but the second avoids an extra process.
- **Regex anchors:** `grep "admin"` also matches `administrator` or `admin2`; use `-w` or anchors (`^admin$`) for exact matches.
- **sort before uniq:** `uniq` only removes consecutive duplicates.
- **Exit codes:** `$?` is 0 on success (match found) and non-zero otherwise; `if` tests it.
- **Quotes:** double quotes expand `$VAR`, single quotes keep it literal.
- **Redirections and process substitution:** `exec > file 2>&1`, `<(command)`.
- **Safe file handling:** `find -print0` with `xargs -0` copes with unusual file names.
- **Wait loops:** `until` repeats a check until a condition becomes true.
