# **Timpi Collector v2 — Docker Installation Guide**


Timpi Collectors are decentralized “workers” that crawl and index websites for the **Timpi Search Engine** — privately, securely, and without ads or tracking.

This Docker edition runs completely in the background. It does **not** update itself — add **Watchtower** ([§8](#autoupdate)) and every Timpi node on the machine stays current automatically, or update by hand whenever you choose.

---

<img width="1024" height="576" alt="Timpi Collector" src="https://github.com/user-attachments/assets/8dcd810f-fa30-4912-ac11-c63417ec15bc" />

---

## **Table of Contents**

1. [Overview](#overview)
2. [Get Your GUID](#guid)
3. [About Collector v2 (Docker Edition)](#about)
4. [System Requirements](#requirements)
5. [Install Docker](#dockerinstall)
6. [Run the Collector Container](#run)
7. [Verify It’s Running](#verify)
8. [Keeping Your Collector Updated](#autoupdate)
9. [Verify Auto-Updates and Check Your Version](#verifyupdate)
10. [Update Right Now (Optional)](#forceupdate)
11. [Advanced Options](#advanced)
12. [Running Multiple Collectors (for multiple NFTs / GUIDs)](#multi)
13. [Monitoring and Health Check](#monitoring)
14. [Statistics, Workers and Threads](#cli)
15. [Troubleshooting](#troubleshooting)
16. [Command Reference](#commands)

---

<a name="overview"></a>

## 1. Overview

---

> **Support Policy**
>
> Timpi officially supports installations on **Windows 10/11**, **native Linux (Ubuntu)**, and **Docker running on native Linux**.  
>  
> Other environments — including **Proxmox**, **LXC containers**, **nested virtualization**, or **emulated systems** — are considered **unsupported**.  
>  
> You are free to experiment with these setups, but please note that **technical support and helpdesk tickets are only available for supported platforms**.  
> For the best performance and reliability, always use a fully supported operating system.

---


The **Timpi Collector v2 (Docker Edition)** contains:

* `TimpiCollector` — main worker process
* Updates are handled by **Watchtower** ([§8](#autoupdate)), not by the Collector itself

Everything runs **inside** the container — no external scripts or manual work needed.

---

<a name="guid"></a>

## 2. Get Your GUID

Open **[My Nodes](https://timpi.se/my-nodes.html)** and sign in with the wallet that holds your Collector NFT.

Click your Collector and use **Copy GUID**, or **Create GUID** if it has none yet. **Check now** tests whether your node is online.
Step by step with pictures: [Timpi Node Registration Guide](https://github.com/Timpi-official/Nodes/blob/main/Registration/RegisterNodes.md).

You don't need to set Workers & Threads: the coordinator sizes your node. To keep the load on your machine
below a level you choose, set your own ceiling on the machine ([§14](#cli)).

---

<a name="about"></a>

## 3. About Collector v2 (Docker Edition)

| Feature              | Description                                                                 |
| :------------------- | :------------------------------------------------------                     |
| Headless          | No window, no open ports — it only makes outgoing connections               |
| Auto-Updating     | Via **Watchtower** ([§8](#autoupdate)) — the Collector does not self-update |
| Self-Healing      | `--restart unless-stopped` starts it again after a crash or reboot           |
| Coordinator Managed | The coordinator sets workers & threads; your own ceiling is optional ([§14](#cli)) |
| Log Files         | One file per day, `/opt/timpi/TimpiCollectorLogsYYYYMMDD.log`, at most 20 MB each, the last 7 files are kept |

---

<a name="requirements"></a>

## 4. System Requirements

| Resource | Minimum                    |
| :------- | :------------------------- |
| OS       | Ubuntu 22.04 LTS (64-bit)  |
| CPU      | 2 cores                    |
| RAM      | 2 GB                       |
| Storage  | 1 GB free (SSD preferred)  |
| Network  | Stable broadband (no caps) |

---

<a name="dockerinstall"></a>

## 5. Install Docker

```bash
sudo apt update
sudo apt install -y apt-transport-https ca-certificates curl software-properties-common
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
  sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update && sudo apt install -y docker-ce
sudo systemctl enable --now docker
```

Check Docker:

```bash
sudo systemctl status docker
```

---

<a name="run"></a>

## 6. Run the Collector Container


---

![Important](https://img.shields.io/badge/IMPORTANT-Replace%20YOUR--GUID--HERE-red?style=for-the-badge)

> **Replace** <span style="color:red; font-weight:bold">YOUR-GUID-HERE</span> **with your actual GUID from [My Nodes](https://timpi.se/my-nodes.html) before running the command below.**

**Already running a Collector?** Read [Coming from an older version](#migrate) first, so you keep your page counter and limits.

**1. Download the newest image.** If this fails, stop here; nothing has changed yet.

```bash
sudo docker pull timpiltd/timpi-collector:latest
```

**2. Start the Collector with your GUID**

```bash
sudo docker run -d --name timpi-collector \
  --log-opt max-size=10m --log-opt max-file=3 \
  --restart unless-stopped \
  -e GUID=YOUR-GUID-HERE \
  -v timpi-collector-data:/data \
  timpiltd/timpi-collector:latest
```

The line `-v timpi-collector-data:/data` keeps your limits, log level and page counter in a Docker volume, so
they survive updates. Without it the Collector still works, but all three go back to their defaults at every update.

<a name="migrate"></a>

### Coming from an older version

Collectors started before 2.1.1 have no volume. Recreate yours **once** with the new command; after that,
Watchtower keeps everything. Use your own container name if it isn't `timpi-collector`.

```bash
# 1. Download first. If this fails, stop here.
sudo docker pull timpiltd/timpi-collector:latest

# 2. Show your GUID, you need it in step 5
sudo docker inspect timpi-collector --format '{{range .Config.Env}}{{println .}}{{end}}' | grep GUID

# 3. Save your page counter and limits ("Could not find the file" is fine: then there is nothing to save)
sudo docker cp timpi-collector:/opt/timpi/CollectorStats.json .
sudo docker cp timpi-collector:/opt/timpi/CollectorSettings.json .

# 4. Stop and remove the old container
sudo docker stop timpi-collector
sudo docker rm timpi-collector

# 5. Create the new one with your GUID (create, not run: it starts in step 7)
sudo docker create --name timpi-collector \
  --log-opt max-size=10m --log-opt max-file=3 \
  --restart unless-stopped \
  -e GUID=YOUR-GUID-HERE \
  -v timpi-collector-data:/data \
  timpiltd/timpi-collector:latest

# 6. Put the saved files in place
sudo docker cp CollectorStats.json timpi-collector:/data/
sudo docker cp CollectorSettings.json timpi-collector:/data/

# 7. Start it and check the counter
sudo docker start timpi-collector
sudo docker exec -w /opt/timpi timpi-collector ./TimpiCollector stats
```

Your rewards don't depend on the counter. If you don't mind that it starts again from 0, skip steps 3 and 6.

---

<a name="verify"></a>

## 7. Verify It’s Running

```bash
sudo docker ps --filter name=timpi-collector
```

Expected — the container is up:

```
CONTAINER ID   IMAGE                             STATUS        NAMES
3348866e699d   timpiltd/timpi-collector:latest   Up 2 hours    timpi-collector
```

> `Up` is all you get — the image has no healthcheck, so it never reports `(healthy)`. And `Up` only means
> the container is running: see [§13](#monitoring) to confirm it is actually **crawling**.

### View the logs

```bash
sudo docker logs --tail 50 -f timpi-collector
```

You should see it start, reach a coordinator and get its settings:

```
[INF] Collector 2.1.1 was started on Ubuntu 22.04.5 LTS (data folder /data, logs in /opt/timpi)
[INF] Currently on version 2.1.1, logging level Information
[INF] Connected to coordinator http://tap7.timpi.network:4014 as 1a2b3c4d…
[INF] Workers set by the coordinator: 10
[INF] Threads per worker set by the coordinator: 2
```

Then, every 5 minutes, one summary line:

```
[INF] Last 5 min: 19 domains (+9 skipped, no DNS), 531 pages crawled, 405 pages delivered in 10 uploads; workers 10/10; upload queue empty
```

![Log of a Collector 2.1.1 that started correctly](images/docker-startup.png)

* **pages crawled** = fetched from websites; **pages delivered** = accepted by a GeoCore. Both above 0 means
  everything works.
* **skipped, no DNS** = domains whose name does not resolve right now. Normal; they are handed out again later.
* **domains** = domains finished in those 5 minutes. **0 domains** while pages are still crawled is normal: the
  workers are busy with large sites that take longer than 5 minutes.
* **GeoCore busy N times (address N)** may appear when a GeoCore asks the Collector to wait. That is normal. The
  pages go to another GeoCore meanwhile, and the line names the busiest ones.
* **GeoCore … is busy (429) since 18:27; sending to … meanwhile** appears when one stays busy for more than 2 minutes,
  and **… accepts uploads again after 7.6 min** when it's back. You don't need to do anything.
* **N uploads interrupted (network, retried)** = the connection to a GeoCore dropped or timed out during an
  upload. Nothing is lost; the pages stay in the upload queue and are sent again.
* **upload queue** = pages waiting for a GeoCore. A queue that only grows over several summaries means the
  Collector cannot deliver — see [§15](#troubleshooting). While uploads are failing you may also see
  `Pending content: 1 batch / 0 MB waiting, next try in 37 s`; that is the Collector waiting before it tries again.

### Change the log level

The default level is **Information**, which is what this guide assumes: a short startup block and one
summary line every 5 minutes. Use **Debug** or **Verbose** only while troubleshooting; they log every
domain and every upload.

#### Set log level to ERROR

> At `Error` you also lose the 5-minute summary line, so you can no longer see from the log that the
> Collector is crawling. Prefer `Information`.

```bash
sudo docker exec timpi-collector sh -c 'sed -i "s/\"LogLevel\" *: *\"[A-Za-z]*\"/\"LogLevel\":\"Error\"/" /data/CollectorSettings.json'
sudo docker restart timpi-collector
```

#### Back to the default (INFORMATION)

```bash
sudo docker exec timpi-collector sh -c 'sed -i "s/\"LogLevel\" *: *\"[A-Za-z]*\"/\"LogLevel\":\"Information\"/" /data/CollectorSettings.json'
sudo docker restart timpi-collector
```

#### Set log level to VERBOSE

```bash
sudo docker exec timpi-collector sh -c 'sed -i "s/\"LogLevel\" *: *\"[A-Za-z]*\"/\"LogLevel\":\"Verbose\"/" /data/CollectorSettings.json'
sudo docker restart timpi-collector
```

> The log level is kept across updates when you use the volume from [§6](#run).
> `No such file` means the Collector was started before 2.1.1; see [Coming from an older version](#migrate).

---

<a name="autoupdate"></a>

## 8. Keeping Your Collector Updated

The Collector does **not** update itself. The old in-container auto-updater has been removed, so a Collector
started with the command in §6 keeps running the image it was pulled with — forever — until you update it.

To get automatic updates, run **one Watchtower container**. It watches Docker Hub and replaces your
Collector whenever a new version ships (your GUID is kept). One Watchtower covers **every** Timpi
node on the machine. Paste it exactly as-is — there is nothing to edit:

```bash
sudo docker rm -f watchtower 2>/dev/null

sudo docker run -d \
  --log-opt max-size=10m --log-opt max-file=3 \
  --name watchtower \
  --restart unless-stopped \
  -e DOCKER_API_VERSION=1.44 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  containrrr/watchtower --interval 3600 --cleanup \
  geocore geocore2 geocore3 geocore4 \
  guardian1 guardian2 guardian3 guardian4 \
  timpi-collector timpi-collector-1 timpi-collector-2 timpi-collector-3 \
  timpi-collector-4 timpi-collector-5 timpi-collector-test
```

* It covers every Collector (§12), plus any GeoCore or Guardian on the same machine. Names you don't run are
  simply ignored, so the list is safe to paste as-is. Only add a name if `sudo docker ps` shows one that
  isn't listed.
* The **first line** removes any Watchtower you already have — Docker won't start a second container called
  `watchtower`, and an older one likely watches only a single node.
* `-e DOCKER_API_VERSION=1.44` is **required** — without it Watchtower crash-loops on modern Docker.
* Your GUID is kept. Your limits, log level and page counter are kept too, if the Collector was started with the volume from [§6](#run).
* Nothing to clean up: Watchtower removes the old image.

---

### Updating without Watchtower

If you'd rather not run Watchtower, you can update by hand — but note your GUID **first**. It is
passed in when the container is created and is not stored anywhere else, so you need it to recreate
the container:

```bash
sudo docker inspect timpi-collector --format '{{range .Config.Env}}{{println .}}{{end}}' | grep GUID
```

Then pull the new image and recreate the Collector with that same GUID. If the pull fails, stop there.

```bash
sudo docker pull timpiltd/timpi-collector:latest
sudo docker stop timpi-collector
sudo docker rm timpi-collector
sudo docker run -d --name timpi-collector \
  --log-opt max-size=10m --log-opt max-file=3 \
  --restart unless-stopped \
  -e GUID=YOUR-GUID-HERE \
  -v timpi-collector-data:/data \
  timpiltd/timpi-collector:latest
```

Confirm the new version with the checks in [§9](#verifyupdate).

* Running several Collectors ([§12](#multi))? Repeat this per container, using each one's own name
  and GUID — `timpi-collector-1`, `timpi-collector-2`, and so on.
* `docker pull` on its own changes nothing. The container keeps running the image it was created
  with until you recreate it, which is what the `stop`, `rm` and `run` lines above do.

---

<a name="verifyupdate"></a>

## 9. Verify Auto-Updates and Check Your Version

**Is Watchtower covering this Collector?**

```bash
sudo docker logs watchtower --tail 20
```

```text
Only checking containers which name matches "geocore" or "timpi-collector" or ...
Scheduling first run: 2026-07-16 23:06:45 +0000 UTC
```

* The **first** line must include your Collector's name.
* The **second** shows the first check is an hour away — the log stays quiet until then. That's normal,
  **not** a failure.

**What version am I on?**

```bash
sudo docker logs timpi-collector | grep "Currently on version" | tail -1
```

```text
[INF] Currently on version 2.1.1, logging level Information
```

**Persistent log file** (inside the container):

```bash
sudo docker exec timpi-collector sh -c 'ls /opt/timpi/TimpiCollectorLogs*.log'
sudo docker exec timpi-collector sh -c 'tail -20 /opt/timpi/TimpiCollectorLogs*.log'
```

---

<a name="forceupdate"></a>

## 10. Update Right Now (Optional)

Don't want to wait up to an hour for Watchtower's next check? Run the same list once. It updates immediately
and its last line reports what it covered — `Scanned` should equal the number of Timpi nodes you run:

```bash
sudo docker run --rm \
  -e DOCKER_API_VERSION=1.44 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  containrrr/watchtower --run-once --cleanup \
  geocore geocore2 geocore3 geocore4 \
  guardian1 guardian2 guardian3 guardian4 \
  timpi-collector timpi-collector-1 timpi-collector-2 timpi-collector-3 \
  timpi-collector-4 timpi-collector-5 timpi-collector-test
```

```text
Session done   Failed=0 Scanned=1 Updated=1
```

This works whether or not you run Watchtower in the background.

---

<a name="advanced"></a>

## 11. Advanced Options

| Option                          | Description                | Example                  |
| :------------------------------ | :------------------------- | :----------------------- |
| `--cpus`                        | Limit CPU cores            | `--cpus="2"`             |
| `--memory`                      | Limit RAM                  | `--memory="2g"`          |
| `--memory-swap`                 | Add swap                   | `--memory-swap="4g"`     |
| `--net=host`                    | Use host network           | `--net=host`             |
| `--ulimit nofile=65536:65536`   | Raise file limit           | Recommended              |
| `-e TZ=`                        | Timezone                   | `-e TZ=Europe/Stockholm` |

---

<a name="multi"></a>

## 12. Running Multiple Collectors (for multiple NFTs / GUIDs)

If you own **multiple Collector NFTs**, each with its **own GUID**,
you can run multiple containers on the same host — one per GUID.

### Example: Run 3 Collectors on One Machine

| Collector Name      | GUID Example |
| :------------------ | :----------- | 
| `timpi-collector-1` | `GUID1-xxxx` |
| `timpi-collector-2` | `GUID2-yyyy` |
| `timpi-collector-3` |`GUID3-zzzz` |

Commands:

```bash
sudo docker run -d --name timpi-collector-1 \
  --log-opt max-size=10m --log-opt max-file=3 \
  --restart unless-stopped \
  -e GUID=GUID1-xxxx \
  -v timpi-collector-1-data:/data \
  timpiltd/timpi-collector:latest

sudo docker run -d --name timpi-collector-2 \
  --log-opt max-size=10m --log-opt max-file=3 \
  --restart unless-stopped \
  -e GUID=GUID2-yyyy \
  -v timpi-collector-2-data:/data \
  timpiltd/timpi-collector:latest

sudo docker run -d --name timpi-collector-3 \
  --log-opt max-size=10m --log-opt max-file=3 \
  --restart unless-stopped \
  -e GUID=GUID3-zzzz \
  -v timpi-collector-3-data:/data \
  timpiltd/timpi-collector:latest
```

Each container runs independently:

* Separate GUID
* Separate log files, limits and page counters ([§14](#cli))
* **Its own volume name.** Never give two Collectors the same volume; they would overwrite each other's limits and counter
* Safe to run on the same machine — Collectors need no ports, so nothing can clash

Tip: Give each collector a unique name (`timpi-collector-1`, `timpi-collector-2`, etc.) — the
Watchtower command in [§8](#autoupdate) already covers `timpi-collector-1` to `-5`.

---

<a name="monitoring"></a>

## 13. Monitoring and Health Check

**1. Is it running?**

```bash
sudo docker ps --filter name=timpi-collector
```

**2. What version?**

```bash
sudo docker logs timpi-collector | grep "Currently on version" | tail -1
```
```
[INF] Currently on version 2.1.1, logging level Information
```

**3. Is it actually crawling?** — the one that matters. Shows the last three 5-minute summaries:

```bash
sudo docker logs timpi-collector --since 20m | grep "Last 5 min" | tail -3
```

![Three 5-minute summaries with pages crawled and delivered](images/docker-health-check.png)

Pages crawled and pages delivered above 0 means it's working. No summary lines at all on a Collector that
has been up for more than 5 minutes, or 0 pages delivered several times in a row, is worth investigating
(see [§15](#troubleshooting)) — a Collector can be "running" and still deliver nothing.

> Versions before 2.1.0 have no summary line. There, count finished domains instead:
> `sudo docker logs timpi-collector --since 1h | grep -c "finished ok"`

---

<a name="cli"></a>

## 14. Statistics, Workers and Threads

The Collector has a small set of commands you can run **against a container that is already running** —
they read and write the same two files the Collector itself uses, so nothing needs restarting.

> Requires the image published **2026-08-06 or later**. Check with
> `sudo docker exec -w /opt/timpi timpi-collector ./TimpiCollector help` — if you get the help text,
> you have it.

### See how much your node has crawled

```bash
sudo docker exec -w /opt/timpi timpi-collector ./TimpiCollector stats
```

```
Timpi Collector — statistics
  Pages crawled : 279,601
  Lifetime total: 279,601
  Last updated  : 2026-08-06 08:15:22  (12 s ago)
```

**Pages crawled** is the visible counter, **Lifetime total** is everything the node has ever done.
To start the visible counter over without losing the lifetime total:

```bash
sudo docker exec -w /opt/timpi timpi-collector ./TimpiCollector stats reset
```

### Set your own worker and thread limits

By default the coordinator decides how many workers your node runs. If you want your machine to stay
below a certain load — for example on a small VPS or a machine you also use for something else — set
your own ceiling:

```bash
# show current limits
sudo docker exec -w /opt/timpi timpi-collector ./TimpiCollector limits

# set a ceiling: max 20 workers, max 4 threads per worker
sudo docker exec -w /opt/timpi timpi-collector ./TimpiCollector limits 20 4

# back to automatic (coordinator decides)
sudo docker exec -w /opt/timpi timpi-collector ./TimpiCollector limits 0 0
```

![Output of the stats and limits commands](images/docker-stats-limits.png)

* **Workers** = how many domains the node crawls at the same time. **Threads** = how many pages it
  fetches at the same time within one domain.
* `0` means **auto** — no limit of your own, the coordinator decides.
* Hard caps are **75 workers** and **10 threads**; higher values are reduced to those.
* A running Collector picks up a change **within about 2 minutes** — no restart needed. You will see
  it in the log:

  ```
  [INF] Workers: your MaxWorkers limit (20) caps it: 69 -> 20
  ```

  and after `limits 0 0` the coordinator's number comes back: `[INF] Workers set by the coordinator: 20 -> 69`.

* Your limit is a **ceiling**: the Collector runs whichever is lower, the coordinator's number or yours.
  Without a limit it runs exactly what the coordinator sets. Until the coordinator answers, a fresh
  Collector starts with 4 workers and 2 threads.

* Setting a limit does **not** increase your rewards or reduce them — Timpi's reward is based on
  uptime, not on how much you crawl. Size it to your hardware.

> **Do these settings survive an update?** Yes, if the Collector was started with `-v timpi-collector-data:/data`
> ([§6](#run)). Without that line they live inside the container and go back to their defaults (limits = auto,
> counter = 0) at every update. See [Coming from an older version](#migrate).

### What the Collector reports to Timpi

Its job is to send crawled pages, and which domains are finished, to a GeoCore. In addition, when it checks in with
its coordinator about every 2 minutes, it sends a few figures that help us find problems: its version and build, the
platform (Docker or Windows), running workers, pages crawled, delivered and dropped, the size of the upload queue, and
the address of a busy GeoCore. These figures contain no domains and no text from your log.

---

<a name="troubleshooting"></a>

## 15. Troubleshooting

| Issue                       | Cause                                         | Fix                                                |
| :-------------------------- | :-------------------------------------------- | :------------------------------------------------- |
| `ERROR: no node GUID` and the container keeps restarting | Missing GUID | Recreate it with `-e GUID=YOUR-GUID` ([§6](#run)) |
| `Cannot start: the GUID is not in a valid format`, repeated every few seconds | Typing error in the GUID | Copy the GUID again from [My Nodes](https://timpi.se/my-nodes.html) and recreate the container ([§6](#run)) |
| `The coordinator does not know this node` | The GUID is not registered, or belongs to something else | Compare it with [My Nodes](https://timpi.se/my-nodes.html) |
| Collector offline           | Dashboard delay                               | Check `docker logs`                                |
| `0 domains` in a summary    | Workers are on large sites                    | Normal while pages crawled is above 0              |
| `GeoCore busy` / `uploads interrupted` in the summary | A GeoCore is full or the connection dropped | Normal, nothing is lost; the pages are sent again |
| `upload queue` grows in every summary | GeoCores not accepting pages | It holds up to 128 MB; after that the oldest pages are dropped. Check your internet. If it keeps growing, ask in [#nodes-troubleshooting](https://discord.com/channels/946982023245992006/1286644898266873917) |
| `TIMPI_DATA_DIR '/data' is unusable` | The volume can't be written to | The Collector keeps running, but limits and counter are lost at the next update. Recreate it with the command in [§6](#run) |
| Page counter or limits reset after an update | Started without the volume | [Coming from an older version](#migrate) |
| Many `skipped, no DNS`      | Your DNS resolver is failing or filtering     | Normal in small numbers; if almost every domain is skipped, use a public resolver (e.g. `--dns 1.1.1.1`) |
| No `Last 5 min` lines       | Log level set to `Warning` or `Error`         | Set it back to Information (see above)             |
| No updates yet              | No new release                                | Normal                                             |
| Force manual update         | See [Update Right Now](#forceupdate)          |                                                    |

---

<a name="commands"></a>

## 16. Command Reference

| Command                                       | Purpose               |
| :-------------------------------------------- | :-------------------- |
| `docker logs -f timpi-collector`              | View live logs        |
| `docker exec -it timpi-collector bash`        | Enter container       |
| `docker restart timpi-collector`              | Restart collector     |
| `docker stop timpi-collector`                 | Stop the Collector    |
| `docker rm timpi-collector`                   | Remove it once stopped (the volume stays) |
| `docker pull timpiltd/timpi-collector:latest` | Update image manually |
| `docker stats timpi-collector`                | Live CPU/RAM usage    |
| `docker inspect timpi-collector`              | Inspect details       |
| `docker exec -w /opt/timpi timpi-collector ./TimpiCollector stats` | Pages crawled ([§14](#cli)) |
| `docker exec -w /opt/timpi timpi-collector ./TimpiCollector limits` | Show worker/thread limits |
| `docker exec -w /opt/timpi timpi-collector ./TimpiCollector limits 20 4` | Set limits (0 = auto) |

---

## Done!

Your **Timpi Collector v2 (Docker Edition)** now runs:

* Always active with `--restart unless-stopped`
* Kept up to date by Watchtower ([§8](#autoupdate)), if you added it
* A 5-minute summary in `docker logs` that shows it is crawling ([§13](#monitoring))
* Visible on [My Nodes](https://timpi.se/my-nodes.html) and with `/collector <your-guid>` in Discord
* Scalable for multiple NFTs — run one container per GUID

---

