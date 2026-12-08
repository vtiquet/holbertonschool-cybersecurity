# 1x04 Security Automation: Sentinel

> "Stability is not a state, it is a process."

## Overview
Sentinel is a self-healing Bash agent for the lab machine `srv-prod-01` (lab M1-Sentinel).
It reads an external configuration file, audits the system, repairs any deviation
automatically, reports its activity in structured JSON, and persists across reboots
through systemd.

## Goals
- Monitor critical services and files
- Repair them automatically when they are broken or modified
- Log every action as JSON (SIEM-friendly)
- Run in the background with a systemd service and timer

## Constraints
- Idempotent: safe to run repeatedly
- Runs as root via systemd
- No hardcoding: service names, paths and ports come from the config file
- Every script is exactly 2 lines, starts with `#!/bin/bash`, ends with a newline and is executable

## Environment
Developed locally on Kali Linux, deployed to an Ubuntu 22.04 target.

## Workflow
1. Write the script locally.
2. Copy it to the target: `scp -i ~/.ssh/id_ed25519 <file> student@10.42.125.75:~/`
3. Connect: `ssh -i ~/.ssh/id_ed25519 student@10.42.125.75`
4. Run the script on the target to get the flag.
5. Commit and push to GitHub.

## Files
(updated as each task is completed)
