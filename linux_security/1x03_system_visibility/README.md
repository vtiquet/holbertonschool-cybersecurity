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

### 1. The /proc Truth
`1-proc_env.sh` takes a PID and prints the environment of that process
by reading `/proc/<PID>/environ`, converting the null-byte separators to
newlines with `tr`. Reading `/proc` directly bypasses `ps`, so it still
works if the `ps` binary was replaced. The file is only readable by the
process owner or root.

### 2. The Zombie Hunter
`2-zombies.sh` prints the PIDs of all zombie processes, one per line.
It lists every process with its state using `ps`, and `awk` keeps those
whose state is `Z`. A zombie has exited but its parent has not read its
exit status with `wait()`.

### 3. The Family Tree
`3-parent.sh` takes a PID and prints its parent PID. It uses
`ps -o ppid= -p <PID>`, where the trailing `=` removes the header, and
`awk` strips the padding so that only the number remains. Following PPIDs
upward shows what launched a suspicious process.

### 4. The Polite Request
`4-term.sh` takes a PID and sends it SIGTERM (signal 15) with `kill -15`.
SIGTERM asks a process to shut down cleanly: it can catch the signal,
save data, close connections and exit. A process may also ignore it,
which is why SIGKILL exists as a last resort.

### 5. The Terminator
`5-kill.sh` takes a PID and sends it SIGKILL (signal 9) with `kill -9`.
Unlike SIGTERM, SIGKILL is handled by the kernel: the process cannot
catch, block or ignore it, and gets no chance to clean up. It is the last
resort for processes that ignore SIGTERM.

### 6. The Pause
`6-freeze.sh` takes a PID and sends it SIGSTOP. The process is frozen
in memory with all its state intact (state `T` in `ps`), which allows
forensic analysis without killing it. Like SIGKILL, SIGSTOP cannot be
caught or ignored. `SIGCONT` resumes the process.

### 7. The Listener
`7-listening.sh` lists all listening TCP sockets on IPv4 as port numbers
only, one per line, sorted numerically. It uses `ss` with the IPv4, TCP,
listening and numeric options, `grep LISTEN` to keep listening sockets,
`awk` to keep the port after the last colon, and `sort -n` to sort
numerically.

### 8. Port to PID
`8-who_listens.sh` takes a port number and prints the name of the process
listening on it. It uses `lsof -n -P -iTCP:<port> -sTCP:LISTEN` (no host or
port name resolution, TCP sockets on that port, listening state only) and
`awk` to print the command name from the first result. Without root
privileges, `lsof` only shows the caller's own processes.

### 9. User to Process
`9-process_user.sh` takes a PID and prints the username of the process
owner with `ps -o user= -p <PID>`, where the trailing `=` removes the
header. The owner shows what a process is allowed to do: a web server
running as `www-data` suggests a web compromise, while `root` means full
privileges.

### 10. The Time Machine
`10-recent_logs.sh` takes a log file path and prints the sshd lines from
the last 30 minutes, without `journalctl`. It computes the cutoff once
with `date -d '30 minutes ago' +%s`, filters sshd lines with `grep`, and
converts each line's syslog timestamp with `date -d` to compare it with
the cutoff. It runs as root through the lab's rules because `auth.log` is
not readable by unprivileged users.

### 11. The Kernel Ring
`11-kernel.sh` searches for `segfault` lines in the persisted kernel
logs, `/var/log/kern.log` and `/var/log/messages`, each only if it exists,
and prints the full matching lines. It reads log files instead of calling
`dmesg`, which many systems restrict for non-root users. A segfault means a
program accessed memory it was not allowed to and was killed by the kernel.
