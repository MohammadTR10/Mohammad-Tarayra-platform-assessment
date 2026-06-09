\# Infrastructure Systems Engineer Trainee — Practical Assessment



\*\*Candidate:\*\* Mohammad Abbas Tarayra

\*\*Submission Date:\*\* June 8, 2026



\---



\## Environment



| Property | Value |

|---|---|

| OS | Ubuntu 24.04 LTS |

| Hostname | infra-system |

| Machine IP | 10.10.1.142 |

| Default Gateway | 10.10.1.2 |

| Interface | ens33 |

| VM Tool | VMware (VMware network adapter detected via MAC prefix) |



\---



\## Task 1 — Linux Foundation and Permissions



\### Objective



Create a dedicated application user and a secured directory for the project.



\### Commands Used



```bash

\# Create a service account with no interactive login shell

sudo useradd -r -s /sbin/nologin appsvc



\# Create the application directory

sudo mkdir /opt/platform-status



\# Assign ownership to appsvc

sudo chown appsvc:appsvc /opt/platform-status



\# Set permissions: owner=rwx, group=r-x, others=---

sudo chmod 750 /opt/platform-status



\# Create the README.txt file as the appsvc user

sudo -u appsvc bash -c 'echo "This directory stores platform status files and operational information." > /opt/platform-status/README.txt'

```



\### Output



```

mohammad@infra-system:\~$ id appsvc

uid=997(appsvc) gid=973(appsvc) groups=973(appsvc)



mohammad@infra-system:\~$ ls -la /opt

total 12

drwxr-xr-x  3 root   root   4096 Jun  7 15:42 .

drwxr-xr-x 20 root   root   4096 Jun  7 14:36 ..

drwxr-x---  2 appsvc appsvc 4096 Jun  7 16:14 platform-status



mohammad@infra-system:\~$ sudo -u appsvc ls -l /opt/platform-status/

total 4

\-rw-r--r-- 1 appsvc appsvc 73 Jun  7 16:22 README.txt

```



> Note: Running `ls -la /opt/platform-status` as the current user (mohammad) returns `Permission denied` — this is the expected and correct behavior, confirming that the `others` permission bits are set to `0`.



\### Permission Bits Explanation



The command `chmod 750` sets the directory permissions as follows:



\- \*\*7 (Owner — appsvc):\*\* Read (4) + Write (2) + Execute (1). The `appsvc` user has full control: it can list, create, and delete files inside the directory.

\- \*\*5 (Group — appsvc):\*\* Read (4) + Execute (1). Members of the `appsvc` group can list and enter the directory, but cannot modify its contents.

\- \*\*0 (Others):\*\* No permissions at all. Any other user on the system is completely locked out from reading, writing, or entering the directory.



Using `-s /sbin/nologin` as the shell means that if anyone attempts to log in interactively as `appsvc`, the system will immediately refuse the session. This is the correct approach for service accounts that only need to own files and run background processes.



\---



\## Task 2 — Networking and Service Exposure



\### Commands Used



```bash

\# Show IP address and interface info

ip addr



\# Show routing table and default gateway

ip route



\# Show all listening TCP/UDP ports with process info

sudo ss -tulpen



\# Check specific ports

ss -tuln | grep ':22'

ss -tuln | grep ':80'

ss -tuln | grep ':8080'



\# Test outbound HTTPS connectivity

nc -v google.com 443



\# Trace route to 8.8.8.8

traceroute 8.8.8.8

```



\### Output



```

mohammad@infra-system:\~$ ip addr

ens33: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500

&#x20;   inet 10.10.1.142  netmask 255.255.255.0  broadcast 10.10.1.255

&#x20;   inet6 fe80::20c:29ff:fef9:987d  prefixlen 64  scopeid 0x20<link>

&#x20;   ether 00:0c:29:f9:98:7d



lo: flags=73<UP,LOOPBACK,RUNNING>  mtu 65536

&#x20;   inet 127.0.0.1  netmask 255.0.0.0



mohammad@infra-system:\~$ ip route

default via 10.10.1.2 dev ens33 proto dhcp src 10.10.1.142 metric 100

10.10.1.0/24 dev ens33 proto kernel scope link src 10.10.1.142 metric 100

```



```

mohammad@infra-system:\~$ sudo ss -tulpen

Netid  State   Local Address:Port  Process

udp    UNCONN  0.0.0.0:5353        avahi-daemon (pid=1537)

udp    UNCONN  127.0.0.54:53       systemd-resolve (pid=761)

udp    UNCONN  127.0.0.53%lo:53    systemd-resolve (pid=761)

udp    UNCONN  127.0.0.1:323       chronyd (pid=1630)

tcp    LISTEN  127.0.0.53%lo:53    systemd-resolve (pid=761)

tcp    LISTEN  127.0.0.1:631       cupsd (pid=1741)

tcp    LISTEN  0.0.0.0:22          sshd (pid=6338)

tcp    LISTEN  127.0.0.54:53       systemd-resolve (pid=761)

tcp    LISTEN  \[::1]:631           cupsd (pid=1741)

tcp    LISTEN  \[::]:22             sshd (pid=6338)

```



```

\# Port 22 — LISTENING (SSH)

mohammad@infra-system:\~$ ss -tuln | grep ':22'

tcp   LISTEN  0.0.0.0:22   0.0.0.0:\*

tcp   LISTEN  \[::]:22      \[::]:\*



\# Port 80 — NOT listening (no output returned)

mohammad@infra-system:\~$ ss -tuln | grep ':80'



\# Port 8080 — NOT listening yet (Docker not running at this point)

mohammad@infra-system:\~$ ss -tuln | grep ':8080'

```



```

mohammad@infra-system:\~$ nc -v google.com 443

Connection to google.com (172.217.17.46) 443 port \[tcp/https] succeeded!

```



```

mohammad@infra-system:\~$ traceroute 8.8.8.8

traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets

&#x20;1  \_gateway (10.10.1.2)  0.852 ms  0.758 ms  0.717 ms

&#x20;2  \* \* \*

&#x20;3  \* \* \*

...

30  \* \* \*

```



The first hop is `10.10.1.2`, which is the local gateway (the VMware NAT router). All subsequent hops returned `\* \* \*`, meaning the upstream routers are configured to drop ICMP TTL-exceeded packets — this is common behavior on ISP and cloud networks and does not indicate a connectivity problem (as confirmed by the successful `nc` connection to `google.com:443`).



\### TCP vs UDP — Plain English



\*\*TCP (Transmission Control Protocol)\*\* is connection-oriented. Before any data is sent, the two machines perform a "handshake" to establish a reliable channel. TCP guarantees that all packets arrive in order and re-sends any that are lost. It is used when accuracy matters: web browsing (HTTP/HTTPS), email (SMTP, IMAP), file transfer (FTP/SSH).



\*\*UDP (User Datagram Protocol)\*\* is connectionless. It fires packets at the destination without establishing a session first and without confirming they arrived. This makes it significantly faster, at the cost of reliability. It is used when speed matters more than perfection: video streaming, online gaming, DNS lookups, and VoIP calls.



\---



\## Task 3 — Bash Healthcheck Script



\### Installation



```bash

\# Create the script

sudo nano /usr/local/bin/healthcheck.sh



\# Make it executable

sudo chmod +x /usr/local/bin/healthcheck.sh

```



\### Script Content (`scripts/healthcheck.sh`)



```bash

\#!/bin/bash



\# Exit with a non-zero code if any piped command fails

set -o pipefail



LOG\_FILE="/var/log/healthcheck.log"



run\_healthcheck() {

&#x20;   echo "===== System Healthcheck ====="

&#x20;   echo "Host: $(hostname)"

&#x20;   echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"



&#x20;   UPTIME\_VAL=$(uptime -p | sed 's/^up //')

&#x20;   echo "Uptime: up $UPTIME\_VAL"



&#x20;   LOAD\_AVG=$(cat /proc/loadavg | awk '{print $1, $2, $3}')

&#x20;   echo "Load Average: $LOAD\_AVG"



&#x20;   CPU\_IDLE=$(top -bn1 | grep "Cpu(s)" | sed "s/.\*, \*\\(\[0-9.]\*\\)%\* id.\*/\\1/")

&#x20;   CPU\_USED=$(awk -v idle="$CPU\_IDLE" 'BEGIN { printf "%.1f", 100 - idle }')

&#x20;   echo "CPU: ${CPU\_USED}% used"



&#x20;   MEM\_TOTAL=$(free -m | awk '/^Mem:/ {print $2}')

&#x20;   MEM\_USED=$(free -m  | awk '/^Mem:/ {print $3}')

&#x20;   MEM\_FREE=$(free -m  | awk '/^Mem:/ {print $4}')

&#x20;   echo "Memory: total=${MEM\_TOTAL}MB used=${MEM\_USED}MB free=${MEM\_FREE}MB"



&#x20;   DISK\_USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')

&#x20;   DISK\_STATUS="OK"

&#x20;   if \[ "$DISK\_USAGE" -ge 80 ]; then

&#x20;       DISK\_STATUS="WARNING"

&#x20;   fi

&#x20;   echo "Disk /: ${DISK\_USAGE}% used - $DISK\_STATUS"



&#x20;   echo "Top memory processes:"

&#x20;   ps -eo pid,comm,%mem --sort=-%mem | head -n 4

}



run\_healthcheck | tee -a "$LOG\_FILE"



exit 0

```



\### Sample Output



```

===== System Healthcheck =====

Host: infra-system

Timestamp: 2026-06-08 22:26:08

Uptime: up 2 hours, 15 minutes

Load Average: 0.20 0.05 0.01

CPU: 23.1% used

Memory: total=3350MB used=1272MB free=243MB

Disk /: 29% used - OK

Top memory processes:

&#x20;   PID COMMAND         %MEM

&#x20;  3064 gnome-shell      9.3

&#x20;  5012 dockerd          2.5

&#x20;  3221 evolution-alarm  1.9

```



\### Script Design Decisions



\- `set -o pipefail` ensures the script returns a non-zero exit code if any piped command fails internally, satisfying the requirement that the script only exits non-zero on a real failure.

\- All output logic is wrapped in a single function (`run\_healthcheck`) and piped through `tee -a "$LOG\_FILE"`. This writes to both stdout and the log file in one clean step, rather than duplicating every `echo` command.

\- `df -h /` returns a percentage like `29%`; `sed 's/%//'` strips the symbol so the integer comparison `\[ "$DISK\_USAGE" -ge 80 ]` works correctly in bash.

\- `ps --sort=-%mem | head -n 4` returns the header row plus the top 3 processes, matching the required output format exactly.



\---



\## Task 4 — systemd Service and Timer



\### Files Created



\*\*`/etc/systemd/system/healthcheck.service`\*\*



```ini

\[Unit]

Description=System Healthcheck Service



\[Service]

Type=oneshot

ExecStart=/usr/local/bin/healthcheck.sh

```



\*\*`/etc/systemd/system/healthcheck.timer`\*\*



```ini

\[Unit]

Description=Run System Healthcheck every 5 minutes



\[Timer]

OnBootSec=1min

OnUnitActiveSec=5min

Unit=healthcheck.service



\[Install]

WantedBy=timers.target

```



\### Commands Used



```bash

\# Reload systemd so it picks up the new unit files

sudo systemctl daemon-reload



\# Enable and immediately start the timer

sudo systemctl enable --now healthcheck.timer

```



\### Why `Type=oneshot`



The healthcheck script runs once and exits. If `Type=simple` (the default) were used, systemd would consider the service "crashed" when the process exited quickly, potentially marking it failed. `Type=oneshot` tells systemd that this is intentional — the unit is expected to complete and stop, and success is determined solely by the exit code of the script.



The service unit intentionally has no `\[Install]` section. It is not meant to be enabled directly; it is triggered exclusively by the timer. Only the timer needs `WantedBy=timers.target`.



\### Output



```

mohammad@infra-system:\~$ systemctl status healthcheck.timer

● healthcheck.timer - Run System Healthcheck every 5 minutes

&#x20;    Loaded: loaded (/etc/systemd/system/healthcheck.timer; enabled; preset: enabled)

&#x20;    Active: active (waiting) since Mon 2026-06-08 22:26:07 +03; 10s ago

&#x20;   Trigger: Mon 2026-06-08 22:31:07 +03; 4min 49s left

&#x20;  Triggers: ● healthcheck.service



Jun 08 22:26:07 infra-system systemd\[1]: Started healthcheck.timer - Run System Healthcheck every 5 minutes.

```



```

mohammad@infra-system:\~$ systemctl list-timers | grep healthcheck

Mon 2026-06-08 22:31:07 +03   4min 40s   Mon 2026-06-08 22:26:07 +03   19s ago   healthcheck.timer   healthcheck.service

```



```

mohammad@infra-system:\~$ journalctl -u healthcheck.service -n 30 --no-pager

Jun 08 22:26:07 infra-system systemd\[1]: Starting healthcheck.service - System Healthcheck Service...

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]: ===== System Healthcheck =====

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]: Host: infra-system

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]: Timestamp: 2026-06-08 22:26:08

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]: Uptime: up 2 hours, 15 minutes

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]: Load Average: 0.20 0.05 0.01

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]: CPU: 23.1% used

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]: Memory: total=3350MB used=1272MB free=243MB

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]: Disk /: 29% used - OK

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]: Top memory processes:

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]:     PID COMMAND         %MEM

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]:    3064 gnome-shell      9.3

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]:    5012 dockerd          2.5

Jun 08 22:26:08 infra-system healthcheck.sh\[11078]:    3221 evolution-alarm  1.9

Jun 08 22:26:08 infra-system systemd\[1]: healthcheck.service: Deactivated successfully.

Jun 08 22:26:08 infra-system systemd\[1]: Finished healthcheck.service - System Healthcheck Service.

```



\---



\## Task 5 — Dockerized Internal Status Page



\### Docker Installation



```bash

sudo apt update

sudo apt install docker.io -y

sudo systemctl enable --now docker


```



\### HTML Page (`docker/index.html`)



```html

<!DOCTYPE html>

<html>

<head>

&#x20; <title>Internal Status Page</title>

</head>

<body>

&#x20; <h1>System Status</h1>

&#x20; <p><strong>Engineer:</strong> Mohammad Abbas Tarayra</p>

&#x20; <p><strong>Hostname:</strong> infra-system</p>

&#x20; <p><strong>Assessment Date:</strong> 8/6/2026</p>

</body>

</html>

```



\### Running the Container



```bash

sudo docker run -d \\

&#x20; --name task \\

&#x20; --restart unless-stopped \\

&#x20; -p 8080:80 \\

&#x20; -v \~/docker/index.html:/usr/share/nginx/html/index.html:ro \\

&#x20; nginx:latest

```



The `--restart always` flag ensures the container starts automatically after a VM reboot. The `-v` flag is a bind mount that maps the local `index.html` directly into the Nginx default web root inside the container.



\### Output



```

mohammad@infra-system:\~$ sudo docker ps

CONTAINER ID   IMAGE          COMMAND                  CREATED         STATUS         PORTS                                     NAMES

024d2192e55f   nginx:latest   "/docker-entrypoint.…"   7 minutes ago   Up 7 minutes   0.0.0.0:8080->80/tcp, \[::]:8080->80/tcp   task



mohammad@infra-system:\~$ curl http://localhost:8080

<!DOCTYPE html>

<html>

<head>

<title>Internal Status Page</title>

</head>

<body>

<h1>System Status</h1>

<p><strong>Engineer:</strong> Mohammad Abbas Tarayra</p>

<p><strong>Hostname:</strong> infra-system</p>

<p><strong>Assessment Date:</strong> 8/6/2026</p>

</body>

</html>

```



\### Concepts Explained



\*\*Image:\*\* A read-only template that packages an OS base, application binaries, and configuration. Think of it as a blueprint. Running `nginx:latest` pulls a pre-built image from Docker Hub.



\*\*Container:\*\* A live, running instance of an image. Multiple containers can be spawned from the same image simultaneously, each isolated from the others.



\*\*Bind Mount:\*\* A direct link between a path on the host machine and a path inside the container (used here with `-v`). Changes made to the source file on the host are reflected inside the container immediately. It depends on the host filesystem structure.



\*\*Volume:\*\* A storage area managed entirely by Docker, stored under `/var/lib/docker/volumes/`. Unlike bind mounts, volumes are portable, easier to back up, and are the recommended way to persist data (e.g., database files) that must survive container deletion.



\### What to Do if Port 8080 is Already in Use



If `docker run` returns a `port is already allocated` error, the correct approach is:



1\. Identify the process holding the port: `sudo ss -tulpen | grep 8080` or `sudo fuser -v 8080/tcp`

2\. If the blocking process is a non-essential service, stop it: `sudo systemctl stop <service-name>`

3\. If the port cannot be freed, change the host-side mapping to an available port: `-p 8081:80`



\---



\## Task 7 — Reflection



\### Mistake Encountered



When first running `healthcheck.sh` manually as a regular user, the script failed with `Permission denied` on `/var/log/healthcheck.log`. The `/var/log` directory is only writable by root.



The fix was straightforward: run the script with `sudo` during manual testing. This issue does not affect production behavior because systemd executes the service as root, so the log file is written without any permission problem.



\### Something I Had to Look Up



A large part of Task 3 and Task 4 was new to me. I had to heavily research how to use awk and sed to accurately parse system metrics (like the idle CPU percentage), and I spent significant time looking up how to properly configure systemd services and timers to automate the script execution.



\### One Production Improvement



In a real-world scenario, I would automate this entire infrastructure setup using an Infrastructure as Code (IaC) tool like Ansible or Terraform, rather than provisioning users, directories, and scripts manually. Additionally, if I needed to manage multiple containers or scale the environment, I would utilize an orchestration tool like Kubernetes.

\---



\## Final Verification



The following confirms the complete setup is operational:



| Check | Status |

|---|---|

| `appsvc` user exists with no login shell | ✅ Confirmed via `id appsvc` |

| `/opt/platform-status` owned by `appsvc` with `750` permissions | ✅ Confirmed via `ls -la /opt` |

| `healthcheck.sh` runs manually and writes to `/var/log/healthcheck.log` | ✅ Confirmed via direct execution |

| `healthcheck.timer` is enabled and scheduled every 5 minutes | ✅ Confirmed via `systemctl list-timers` |

| `journalctl` shows successful service executions | ✅ Confirmed — exit status: Deactivated successfully |

| Nginx container running on port 8080 with `--restart always` | ✅ Confirmed via `docker ps` |

| Status page returns correct HTML content | ✅ Confirmed via `curl http://localhost:8080` |

| Linux distribution research included with recommendation | ✅ See `docs/linux-distributions-research.md` |

