# 1x03 System Visibility

Dynamic analysis of a compromised Linux server (lab M1-Proc-Net):
processes, network sockets, signals and logs.

## Tasks

### 0. The CPU Hog
`0-hog.sh` prints `PID COMMAND` of the process using the most CPU.
It lists every process with `ps`, sorts by CPU descending, and `awk`
prints the first line after the header, skipping `ps` itself.
Tested on the lab target after deploying with `scp` and running
through `ssh`. The PID changes between runs because the process respawns,
so it is computed each time rather than hard-coded.
