# Holberton School - Cybersecurity

Work from the Linux security track at Holberton School: Bash tools for auditing, hardening and operating Linux systems. Everything is written to be reusable on any Debian/Ubuntu-style machine, not only on the lab targets.

## Projects

All projects live under `linux_security/`:

| Project | Topic | Scripts |
|---------|-------|---------|
| [1x00_linux_fundamentals](linux_security/1x00_linux_fundamentals) | Permissions, special bits (SUID/SGID/sticky), finding secrets and SUID binaries, shared directories, least-privilege sudo wrapper, log policy without ACLs | `0` to `8` |
| [1x01_shell_ops](linux_security/1x01_shell_ops) | Redirections, safe mass renaming, log anonymization, account clean-up, waiting for a service, log rotation | `0` to `7` |
| [1x02_identity_management](linux_security/1x02_identity_management) | Identity audit and hardening: ghost UID 0 accounts, service shells, dangerous groups, SSH hardening, PAM password policy, MD5 hashes, passwordless onboarding, sudoers | `0` to `7` |

Each project folder has its own `README.md` with a description of every script, how to run it, and the concepts it covers. Each project also includes written review questions on the underlying theory.

## Repository layout

    holbertonschool-cybersecurity/
    └── linux_security/
        ├── 1x00_linux_fundamentals/
        ├── 1x01_shell_ops/
        └── 1x02_identity_management/

Inside each project:

- `N-*.sh` - the script for task N
- `N-flag.txt` - the flag file for task N, as required by the platform
- `README.md` - project documentation

## Environment

- Developed on Kali Linux
- Tested on Ubuntu 22.04 lab containers (Kali, ParrotOS and Ubuntu 22.04+ are supported targets)
- Bash scripts; many tasks require them to be very short (two lines), others may span several lines

## Workflow

1. Write and test each script locally.
2. Copy it to the lab machine with `scp`.
3. Run it there over `ssh` and check the output.
4. Commit and push to GitHub, where the platform runs its automated checks.

Example:

    scp -i ~/.ssh/<key> script.sh student@<target-ip>:~/
    ssh -i ~/.ssh/<key> student@<target-ip> './script.sh'

## Safety

Several scripts change system configuration (SSH, PAM, sudoers, user accounts). Run them only on machines you own or in the provided lab environments, test on non-production systems first, and keep a second SSH session open when editing SSH settings.
