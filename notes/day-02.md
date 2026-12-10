# Day 2: Linux Fundamentals & Healthcheck Script

## 1. `kill -15` vs `kill -9`?
* **`kill -15` (`SIGTERM`)** is a polite stop signal. It asks the process to shut down gracefully so it can finish active requests, flush logs, close database/file handles, and clean up before exiting. Programs can catch and handle `SIGTERM`.
* **`kill -9` (`SIGKILL`)** is a forced kill sent straight to the Linux kernel. The process is terminated immediately and cannot catch, ignore, or clean up after it.
* **Rule of thumb:** Always try `kill -15 <PID>` first; use `kill -9 <PID>` only when a process is frozen or refuses to exit.

## 2. What does `chmod 640` mean?
* Permissions are split into three groups (**Owner**, **Group**, **Others**) using `r=4`, `w=2`, `x=1`:
  * **`6` (`4+2` = `rw-`):** Owner can read and write.
  * **`4` (`4` = `r--`):** Group members can read only.
  * **`0` (`---`):** Others have no access at all.
* **Use case:** Protecting sensitive files like config files with passwords or API keys so the app owner can edit them, a service group can read them, and other local users get `Permission denied`.

## 3. How do you find which process is using port 80?
* Run `ss -tulpn` (or filter with `ss -tulpn | grep :80`).
  * `-t` = TCP, `-u` = UDP, `-l` = listening sockets, `-p` = show process name and PID, `-n` = numeric port numbers (`80` instead of `http`).
* Alternative: `lsof -i :80`.

## 4. `df` shows the disk full but `du` doesn't add up. Why, and how do you fix it?
* **Why:** A large file (such as an active log file) was deleted with `rm` while a running process still held an open file descriptor to it. `rm` removes the filename from the directory immediately, so `du` can no longer see it, but the Linux kernel keeps the disk blocks allocated until every process holding the file closes it.
* **How to fix it:**
  1. Run `lsof +L1` to find processes holding deleted (`link count < 1`) open files.
  2. Restart or stop that process (`kill -15 <PID>` or restart the service) so the file descriptor closes and the kernel releases the disk space.
  3. Verify with `df -h /`.

## 5. Find the top 5 IPs in an access log: what's the command?
```bash
awk '{print $1}' /tmp/access.log | sort | uniq -c | sort -nr | head -5

eof


## 6. "Connection refused" vs "timeout": what's the difference?
* **Connection refused:** The request reached the target host/port, and the OS actively rejected it because no service is listening there (for example, `nginx` is stopped).
* **Timeout:** No response came back within the wait window—usually caused by a firewall, AWS Security Group, Network ACL, or routing issue dropping traffic, or the host being unreachable.

## 6. "Connection refused" vs "timeout": what's the difference?
* **Connection refused:** The request reached the target host/port, and the OS actively rejected it because no service is listening there (for example, `nginx` is stopped).
* **Timeout:** No response came back within the wait window—usually caused by a firewall, AWS Security Group, Network ACL, or routing issue dropping traffic, or the host being unreachable.
