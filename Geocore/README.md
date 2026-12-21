# Timpi GeoCore Node – Official Community Guide

Run a **GeoCore Node** to help power Timpi's decentralized search index. GeoCore collects the pages that
Collector nodes crawl in your region and delivers them to Timpi's index.

<img width="1509" height="850" src="https://github.com/user-attachments/assets/7b69280a-a77b-46d3-85d0-88b517c097bb" />

---

# Table of Contents

1. [What Is a GeoCore Node?](#s1-intro)
2. [System Requirements](#s2-requirements)
3. [Support Notice](#s3-support)
4. [Get Your GUID (My Nodes)](#s4-guid)
5. [Install Docker](#s5-docker)
6. [Install GeoCore](#s6-install)
   * [6.1 Automatic Install (Recommended)](#s6-1-auto)
   * [6.2 Manual Install (Any Port)](#s6-2-manual)
   * [6.3 Open Your Port](#s6-3-port)
   * [6.4 Check That Timpi Can Reach It](#s6-4-check)
7. [Auto-Updates (How Your Node Stays Current)](#s7-autoupdate)
   * [7.1 Already have a node? Turn on auto-updates](#s7-1-existing)
   * [7.2 Verify auto-updates](#s7-2-verify)
8. [Manual Update (Fallback — only without auto-updates)](#s8-manual-update)
9. [Run Multiple GeoCores](#s9-multiple)
10. [Monitor Logs](#s10-logs)
11. [Expected Logs & Outputs](#s11-expected)
    * [11.1 Disk protection: Running / Paused / Emergency](#s11-1-disk)
    * [11.2 Normal warnings you can ignore](#s11-2-normal)
12. [Docker Parameter Reference](#s12-params)
13. [Troubleshooting (incl. Clean Slate / Reset)](#s13-troubleshooting)
14. [Check Your Node](#s14-check)
15. [Community & Support](#s15-community)

---

<a id="s1-intro"></a>

# 1. What Is a GeoCore Node?

A **GeoCore Node** powers Timpi's decentralized network by:

* announcing your physical region (e.g., `Sweden/Stockholm`) to the TAP (Timpi Access Point)
* receiving crawl jobs and crawled pages from the Collector nodes that use it
* delivering those pages to Timpi's index, and reporting finished domains to Timpi's crawl queue

GeoCore is lightweight, Docker-based, and ideal for 24/7 operation.

> **New in this guide:** GeoCore now **updates itself automatically** (via Watchtower). Set it up once
> and you'll never chase manual updates again — see [§7](#s7-autoupdate).
>
> **GeoCore 2.1.0:** built-in **disk protection** (the node pauses instead of crashing when the disk fills up —
> see [§11.1](#s11-1-disk)), much quieter logs, and the node **finds Timpi's DNS servers by itself** — the
> `--dns` flags are no longer needed.

---

> **Short version:** get your GUID on [My Nodes](https://timpi.se/my-nodes.html) ([§4](#s4-guid)) → install
> Docker ([§5](#s5-docker)) → run the install script ([§6.1](#s6-1-auto)) → open your port ([§6.3](#s6-3-port)) →
> click **Check now** on My Nodes ([§6.4](#s6-4-check)). The rest of the guide is reference for later.

---

<a id="s2-requirements"></a>

# 2. System Requirements

| Component | Recommended Minimum           |
| --------- | ----------------------------- |
| OS        | **Ubuntu 22.04 LTS (native)** |
| CPU       | 4 cores                       |
| RAM       | 8 GB                          |
| Storage   | **3 GB free** on the disk that holds Docker (`/var/lib/docker`) — the image is about 0.8 GB, an update briefly needs room for two, and GeoCore keeps waiting pages there (up to 750 MB) and pauses below 1.2 GB free |
| Bandwidth | 50 Mbps                       |
| Uptime    | 95%+                          |
| Port      | **4013/TCP (default)**        |
| DNS       | Automatic — GeoCore 2.1.0+ looks up Timpi's DNS servers itself (no `--dns` flags needed) |
| Docker    | Required                      |

---

<a id="s3-support"></a>

# 3. Support Notice

Timpi officially supports:

* Ubuntu 22.04 LTS
* Native Docker (not Snap)
* FluxOS Marketplace deployments

Not officially supported (the community may help, Timpi support can't):

* Windows, WSL, macOS
* Proxmox LXC
* Other Linux distributions

---

<a id="s4-guid"></a>

# 4. Get Your GUID (My Nodes)

You need a **GUID** (your node's identity) before installing. You get it on **[My Nodes](https://timpi.se/my-nodes.html)**:

1. Open **<https://timpi.se/my-nodes.html>** and click **Connect Keplr**. Use the wallet that holds your GeoCore NFT.
   Keplr asks you to sign a short sign-in message. It is not a transaction: it costs nothing and can't move your
   NTMPI or NFTs.

   ![My Nodes sign-in](../Registration/images/my-nodes-sign-in.png)

2. **New NFT without a GUID?** It shows **No GUID**. Click the node, then **Create GUID**.

   ![An NFT without a GUID and the Create GUID button](../Registration/images/my-nodes-create-guid.png)

   The new GUID appears at the top of the page:

   ![GUID created](../Registration/images/my-nodes-guid-created.png)

3. **Already have a GUID?** Click the node and use **Copy GUID**.

   ![A GeoCore with its GUID and the Copy GUID button](../Registration/images/my-nodes-guid.png)

A GUID looks like this (yours is different):

```text
1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d
```

> My Nodes shows only the nodes in the wallet you signed in with. Each NFT has exactly one GUID: if you
> reinstall a node, use the GUID it already has instead of creating a new one.
> Bought the NFT? It keeps its GUID, so copy that one. Listed for sale, or a brand-new wallet on a phone? See the
> notes in the [registration guide](../Registration/RegisterNodes.md#important-notes).

---

<a id="s5-docker"></a>

# 5. Install Docker

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y apt-transport-https ca-certificates curl software-properties-common
```

Add Docker's repo:

```bash
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
```

```bash
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
| sudo tee /etc/apt/sources.list.d/docker.list
```

Install:

```bash
sudo apt update
sudo apt install -y docker-ce
sudo systemctl --no-pager status docker     # expect: active (running)
sudo usermod -aG docker $USER     # then log out and back in
```

> **Don't use Snap Docker** — it can't give containers the access GeoCore needs. If you installed Docker via
> Snap, remove it (`sudo snap remove docker`) and use the steps above.

---

<a id="s6-install"></a>

# 6. Install GeoCore

Two ways — pick one:

* **[6.1 Automatic](#s6-1-auto)** — one command, asks a few questions, also turns on **auto-updates**. *(Recommended.)*
* **[6.2 Manual](#s6-2-manual)** — full control over the `docker run` command and ports.

---

<a id="s6-1-auto"></a>

## 6.1 Automatic Install (Recommended)

```bash
bash <(curl -sSL https://raw.githubusercontent.com/Timpi-official/Nodes/main/Geocore/GC-AutoInstall.sh)
```

The script asks for your **port**, **GUID**, **location** (where the server is; for a rented server/VPS, the
country and city of its data center) and whether to **enable auto-updates** (recommended). It downloads GeoCore,
starts it as a container named `geocore` and, if you said yes, sets up Watchtower so the node keeps itself up to date.

> **Running the script again** (to change the port or location, or to update): it shows the current port, GUID
> and location in `[brackets]`; press Enter to keep them. It downloads the new image first and then replaces the
> container `geocore`, so the node is offline for a few seconds; the data in `/var/timpi` is kept. If the new
> container can't start (for example, the new port is already in use), it starts the previous container again, unchanged.
> Choosing **Yes** for updates replaces an existing container named `watchtower` with one that watches the standard
> Timpi container names listed in [§7.1](#s7-1-existing).
>
> **Wrong GUID?** The script waits up to two minutes for GeoCore to register with Timpi. If GeoCore keeps
> restarting instead, the script says so and shows the reason, usually `GeoCore not found` (see [§13](#s13-troubleshooting)).

#### Example run

![The install script asks for port, GUID, location and automatic updates](images/geocore-install.png)

Next: **[6.3 Open Your Port](#s6-3-port)** and **[6.4 Check](#s6-4-check)**.

---

<a id="s6-2-manual"></a>

## 6.2 Manual Install (Any Port)

GeoCore can use any free port (default `4013`). Before running the command below:

* replace `your-guid-here` with your GUID and `Sweden/Stockholm` with your country/city;
* for another port, change **all three** `4013`: both sides of `-p 4013:4013` and `COMPORT=4013`.

```bash
sudo docker run -d \
  --log-opt max-size=10m --log-opt max-file=3 \
  --name geocore \
  --pull=always --restart unless-stopped \
  -p 4013:4013 \
  -v /var/timpi:/var/timpi \
  -e COMPORT=4013 \
  -e GUID="your-guid-here" \
  -e LOCATION="Sweden/Stockholm" \
  timpiltd/timpi-geocore:latest
```

> **About DNS:** no `--dns` flags are needed. At startup GeoCore looks up Timpi's DNS servers by name
> (`ns1`/`ns2.timpi.com`) and uses them, so if Timpi ever moves them your node follows automatically. The first log
> line shows what it picked, e.g. `DNS: using 100.42.180.29 100.42.180.99 1.1.1.1 (from ns1/ns2.timpi.com)`.
> Already running with `--dns=100.42.180.29 --dns=100.42.180.99 --dns=1.1.1.1`? That keeps working — nothing to change.

After a manual install, turn on **[auto-updates (§7)](#s7-autoupdate)** so you never have to update by hand.

---

<a id="s6-3-port"></a>

## 6.3 Open Your Port

Timpi must be able to reach your GeoCore from the internet on its port (TCP, `4013` unless you chose another).

**1. The machine's own firewall** (if `sudo ufw status` says `active`):

```bash
sudo ufw allow 4013/tcp
```

**2a. Rented server / VPS:** also open the port in your provider's firewall or "security group" in their web panel,
if they have one (TCP 4013, from anywhere).

**2b. At home:** in your router, forward the port to this machine's local IP address. `hostname -I` lists it
first; it usually starts with `192.168.` or `10.`. Ignore addresses starting with `172.17.`: those belong to Docker.

```text
External:4013 → Internal:4013 (TCP) → this machine's local IP
```

Give the machine a fixed local IP in the router, or the forwarding breaks when it gets a new one.

> Some internet providers don't give you a public IP (called CGNAT): port forwarding then can't work. If the
> check below fails although the forwarding is right, ask your provider for a public IP, or use a VPS.

---

<a id="s6-4-check"></a>

## 6.4 Check That Timpi Can Reach It

A running container is not enough: Timpi must reach it. Wait a few minutes after starting, then:

* **My Nodes:** open <https://timpi.se/my-nodes.html>, click your GeoCore and **Check now** — it should say
  *It answers right now*.
* **or Discord:** `/geocore` with your GUID and port.

If it does not answer, check §6.3 again and the logs ([§10](#s10-logs)). Rewards are counted per night, and My
Nodes shows each night's result for this month.

---

<a id="s7-autoupdate"></a>

# 7. Auto-Updates (How Your Node Stays Current)

Timpi ships new GeoCore versions to `timpiltd/timpi-geocore:latest`. With **auto-updates on**, your node
picks them up by itself — usually within an hour — and you never run manual upgrade steps again.

* Used **Automatic Install (6.1)** and chose **Yes**? You're already set — nothing more to do.
* Did a **Manual Install (6.2)**, or already have a node running? → follow [7.1](#s7-1-existing) below.

> **Nothing to remove yourself.** When a new version is out, Watchtower stops your old container, pulls the
> new image, recreates it with the **same GUID, port and data**, and deletes the old image — all automatically.

---

<a id="s7-1-existing"></a>

## 7.1 Already have a node? Turn on auto-updates (one time)

**Step 1 — find your GeoCore's container name:**

```bash
sudo docker ps
```

Look at the **NAMES** column (far right), e.g.:

```text
CONTAINER ID   IMAGE                           NAMES
abc123def456   timpiltd/timpi-geocore:latest   geocore
```

Here the name is `geocore`. Yours might be `geocore` or a random name like `epic_satoshi` — note it for Step 2.

**Step 2 — start Watchtower.** It updates only containers whose name is in the list below. Is your GeoCore's
name (Step 1) not in the list, for example a random name like `epic_satoshi`? Add it at the end of the list, in
both commands of this section. Otherwise paste it as-is:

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

* Run this **once**. From now on every Timpi node on this machine **with a name in the list** updates itself
  automatically — GeoCores, Guardians and Collectors. Names you don't run are simply ignored.
* The first line removes any Watchtower you already have: Docker won't start a second one called
  `watchtower`, and an older one likely watches only a single node.
* Check what it covers: `Scanned` should equal the number of **running** Timpi containers whose name is in the
  list (compare with `sudo docker ps`). If it is lower, add the missing names to both commands:
  ```bash
  sudo docker run --rm -e DOCKER_API_VERSION=1.44 \
    -v /var/run/docker.sock:/var/run/docker.sock \
    containrrr/watchtower --run-once --cleanup \
    geocore geocore2 geocore3 geocore4 \
    guardian1 guardian2 guardian3 guardian4 \
    timpi-collector timpi-collector-1 timpi-collector-2 timpi-collector-3 \
    timpi-collector-4 timpi-collector-5 timpi-collector-test
  ```
  This also pulls any pending update immediately. The background Watchtower's own first check is an
  hour after you start it, so `docker logs watchtower` stays quiet until then — that's normal.
* The `-e DOCKER_API_VERSION=1.44` line is **required** — without it Watchtower won't start on modern Docker.
* Leave `--name watchtower` (line 2) alone — that's Watchtower's own name, not your node.
* Running **several GeoCores** (see [§9](#s9-multiple))? They're already covered — the list above includes
  `geocore2` and `geocore3`. To watch *every* container on the machine instead (including non-Timpi ones),
  omit the names entirely.

---

<a id="s7-2-verify"></a>

## 7.2 Verify auto-updates

```bash
sudo docker ps --filter name=watchtower
sudo docker logs watchtower --tail 20
```

Two lines tell you it's set up correctly:

```text
Only checking containers which name matches "geocore" or "geocore2" or ...
Scheduling first run: 2026-07-16 23:06:45 +0000 UTC
```

* The **first** line lists what it will update — your node's name must be in it.
* The **second** shows the first check is an hour away. That's why the log stays quiet until then; it is
  **not** a failure. To update right now instead, use the one-time run in [7.1](#s7-1-existing).

---

<a id="s8-manual-update"></a>

# 8. Manual Update (Fallback)

> **Most operators never need this** — auto-updates ([§7](#s7-autoupdate)) handle it. These steps are only for
> nodes **without** Watchtower, or if you want to force an update right now. Installed with the script? Simply run
> the script again ([§6.1](#s6-1-auto)) — it does all of this for you.

Your container may have another name than `geocore` (check `sudo docker ps`); then use that name below. First write
down its settings, you need them in step 3:

```bash
sudo docker inspect geocore --format '{{range .Config.Env}}{{println .}}{{end}}' | grep -E '^(GUID|COMPORT|LOCATION)='
```

```bash
# 1) Pull the newest image. If this fails, stop here: your current GeoCore keeps running.
sudo docker pull timpiltd/timpi-geocore:latest

# 2) Stop & remove the current container (your GUID and data stay on disk in /var/timpi)
sudo docker stop geocore
sudo docker rm geocore

# 3) Re-run with YOUR settings from above (GUID, port in -p and COMPORT, location)
sudo docker run -d \
  --log-opt max-size=10m --log-opt max-file=3 \
  --name geocore \
  --pull=always --restart unless-stopped \
  -p 4013:4013 \
  -v /var/timpi:/var/timpi \
  -e COMPORT=4013 \
  -e GUID="your-guid" \
  -e LOCATION="Sweden/Stockholm" \
  timpiltd/timpi-geocore:latest

# 4) Remove the old image (keeps disk clean)
sudo docker image prune -f
```

---

<a id="s9-multiple"></a>

# 9. Run Multiple GeoCores

Each node on the same machine needs its **own**: container **name**, **port**, **host volume path**, and **GUID**.
Only change the **host** side of `-v` (left of the colon) — keep the container side `/var/timpi` exactly as-is.

```bash
# GeoCore #2
sudo docker run -d --name geocore2 \
  --log-opt max-size=10m --log-opt max-file=3 \
  --pull=always --restart unless-stopped \
  -p 4015:4015 -v /var/timpi2:/var/timpi \
  -e COMPORT=4015 -e GUID="your-second-guid" -e LOCATION="Sweden/Stockholm" \
  timpiltd/timpi-geocore:latest

# GeoCore #3
sudo docker run -d --name geocore3 \
  --log-opt max-size=10m --log-opt max-file=3 \
  --pull=always --restart unless-stopped \
  -p 4016:4016 -v /var/timpi3:/var/timpi \
  -e COMPORT=4016 -e GUID="your-third-guid" -e LOCATION="Sweden/Stockholm" \
  timpiltd/timpi-geocore:latest
```

Unique per node: `--name`, `-p` host port, host volume path, `COMPORT`, `GUID`.

> **One Watchtower covers all of them** — list every name (or omit names to watch all):
> `... --cleanup geocore geocore2 geocore3`. See [§7.1](#s7-1-existing).

---

<a id="s10-logs"></a>

# 10. Monitor Logs

**One GeoCore:**

```bash
sudo docker logs -f --tail 50 geocore
```

Press **Ctrl + C** to stop watching — GeoCore keeps running.

**Multiple GeoCores** — select by port so Docker picks exactly one:

```bash
sudo docker logs -f $(sudo docker ps --filter "publish=4015" -q)
```

**Log files on disk:**

```bash
sudo tail -n 50 -f $(ls -t /var/timpi/GeoCore/logs/GeoCore-log*.txt | head -n 1)
ls -l /var/timpi/GeoCore/logs        # list all
```

> These paths use `/var/timpi` (the default volume). If a node uses a different host path
> (e.g. `-v /var/timpi2:/var/timpi`), look under that path instead — e.g. `/var/timpi2/GeoCore/logs/`.
> The `docker logs` commands above work by name/port regardless of the volume path.

Handy alias (optional):

```bash
alias geocorelog='sudo tail -f $(ls -t /var/timpi/GeoCore/logs/GeoCore-log*.txt | head -n 1)'
```

**DataCom logs:**

```bash
sudo tail -f $(ls -t /var/timpi/Datacom-log*.txt | head -n 1)
```

---

<a id="s11-expected"></a>

# 11. Expected Logs & Outputs

**Healthy GeoCore startup** (key lines — they may not all appear together; numbers, regions and ports vary):

```text
DNS: using 100.42.180.29 100.42.180.99 1.1.1.1 (from ns1/ns2.timpi.com)
Starting TimpiDataCom...
Starting TimpiGeoCore...
INFO: GeoCore is running on the main network
GeoCore: Production mode detected.
INFO: DataCom log folder: /var/timpi (standard)
INFO: GeoCore log level: Warning (standard)
Environment variable 'GUID' found - <YOUR-GUID>.
GeoCore: ConnectionPort port = 4013
Environment variable 'LOCATION' found - Sweden/Stockholm.
---------------------------- GeoCore: System test done ----------------------------
INFO: GeoCore version 2.1.0 (auto-update check: server offers 1.2.0 - nothing to update)
INFO: GeoCore Node information received from TAP. NA - USEC
INFO: disk guard Unknown -> Running: spool 0 MB, free 12172 MB (pause at spool 750 MB / free 1200 MB, resume below 400 MB; crawl intake running)
      Now listening on: http://[::]:4013
      Application started. Press Ctrl+C to shut down.
INFO: DataCom version 1.3.0 (auto-update check: server offers 1.2.0 - nothing to update)
```

![Log of a GeoCore 2.1.0 that started correctly](images/geocore-startup.png)

> **Your version is the first number:** `GeoCore version 2.1.0`. The "server offers 1.2.0" part is an old built-in
> update check that Timpi no longer uses (updates come through Docker / Watchtower, [§7](#s7-autoupdate)) — it is
> lower than your version, so "nothing to update" is exactly right.
>
> On older versions this line looked like `Got version 1.2.0 from core - Own version: 2.0.1` and startup showed
> `ERROR: Log_Folder missing` / `ERROR: DEBUG_LEVEL missing`. Those "errors" were harmless — they only meant the
> default was used.

**Working normally** — once collectors are connected (every few minutes, numbers vary):

```bash
sudo docker logs geocore --since 1h 2>&1 | grep -E "Queued/uploaded|reported|Forwarded" | tail -12
```

![Log lines of a GeoCore 2.1.0 that is working normally](images/geocore-working.png)

* `Queued/uploaded … via DataGate` = crawled pages delivered to Timpi's index. This is the line that shows your
  node is doing useful work.
* `collector neutaro1… reported 0 new and 1 finished domains` = a collector that uses your GeoCore told it which
  domains it finished. `(+N similar in the last 60 s)` = repeated messages are summarised once a minute instead of
  printed one by one.
* `Forwarded N domains to operator` = your GeoCore passed those reports on to Timpi's crawl queue.
* `GeoCore version 2.1.0 (…)` and `DataCom version 1.3.0 (…)` come back regularly; `statistics timer tick 1…3`
  appears only right after start. Both are normal.

> **DataCom** runs alongside GeoCore (`Starting TimpiDataCom...`) and delivers the pages. Its detailed logs are in
> `/var/timpi/Datacom-log*.txt` — see [§10](#s10-logs).

---

<a id="s11-1-disk"></a>

## 11.1 Disk protection: Running / Paused / Emergency

GeoCore keeps crawled pages on disk until they are delivered. If they can't be delivered (or the disk fills up for
another reason), it protects itself instead of crashing. Every change is one log line starting with
`INFO: disk guard`:

| State | What it means | What you do |
| ----- | ------------- | ----------- |
| `Running` | Normal. | Nothing. |
| `Paused` | Too many pages waiting, or free disk low while pages are waiting. New crawl jobs and uploads are refused; collectors keep their pages and send them to another GeoCore. Delivery continues. **Your node still counts as online.** | Nothing — it goes back to `Running` by itself once the backlog is delivered. If it stays paused for hours, free up disk space. |
| `Emergency` | Free disk almost gone (≤ 500 MB). The oldest waiting files are removed so the machine keeps working. | Free up disk space (`df -h`). It recovers by itself. |

Example:

```text
INFO: disk guard Running -> Paused: spool 760 MB, free 9400 MB (pause at spool 750 MB / free 1200 MB, resume below 400 MB; crawl intake paused; ... recovery is automatic)
INFO: disk guard Paused -> Running: spool 380 MB, free 9800 MB (...; crawl intake running)
```

The same lines from a test machine whose disk was filled on purpose — it recovered by itself. (Low free disk alone does not pause the node; it pauses only when its own waiting pages take part of the space, so
`Running` with little free disk is normal.)

![Disk guard going from Running to Emergency, Paused and back to Running](images/geocore-disk-guard.png)

---

<a id="s11-2-normal"></a>

## 11.2 Normal warnings you can ignore

![Warnings for regions that are switched off](images/geocore-normal-warnings.png)

```text
WARNING: giving up on _tIndex_EU1 for now (The operation was canceled.; 95 pages stay buffered); next try 15:50:55 UTC (down > 30 min: treated as dead, not holding reads); other collections go on
```

One of Timpi's storage servers for that region is unreachable (some regions are switched off on purpose from time
to time). Your node retries by itself and keeps delivering every other region. Not a problem with your node, and
it does not affect your rewards.

```text
ERROR: SendToDataGateAsync to _tIndex_SA2: The operation was canceled.
Error: sending 2 pages to _tIndex_SA2 failed (attempt 1/3)
```

A delivery took too long and is tried again (up to 3 times, then the line above). A few of these, also for
`_tIndex_USCE`, are normal. Only worry if there are no `Queued/uploaded … _tIndex_USCE` lines at all for hours.

```text
WARNING: _tIndex_SA1 unreachable - dropped 154 pages over its 16 MB buffer cap or refused for over 60 min (1231 so far); their source files are released
WARNING: no collection for subRegion 'AS' - 1001 pages dropped so far
```

Pages for a region that has no storage right now are dropped after a while, so they can't fill your disk.
Expected while that region is offline.

**When to ask for help:** the container keeps restarting, there are no `Queued/uploaded … _tIndex_USCE` lines for
hours, or the disk guard stays `Paused`/`Emergency` even after you freed disk space. Post the output of
`sudo docker logs --tail 50 geocore` in the troubleshooting channel ([§15](#s15-community)). If it keeps
restarting, add the line from [§13 "It keeps restarting"](#s13-troubleshooting).

---

<a id="s12-params"></a>

# 12. Docker Parameter Reference

| Parameter                   | Description                      |
| --------------------------- | -------------------------------- |
| `--name`                    | Container name (unique per node) |
| `--pull=always`             | Fetch the latest image on (re)create |
| `--restart unless-stopped`  | Auto-restart after reboots       |
| `--log-opt max-size=10m --log-opt max-file=3` | Caps the Docker log at 30 MB so it can't fill your disk (GeoCore's own log files in `/var/timpi` are capped separately) |
| `--dns`                     | **Not needed from 2.1.0** (DNS is found automatically). Existing `--dns` flags keep working |
| `-e TIMPI_DNS=`             | *Optional, advanced:* `TIMPI_DNS="a.b.c.d e.f.g.h"` uses exactly these DNS servers; `TIMPI_DNS=off` keeps Docker's own DNS |
| `-p PORT:PORT`              | GeoCore exposed port             |
| `-v /var/timpiX:/var/timpi` | Data volume (unique host path per node) |
| `-e GUID=`                  | Your node GUID                   |
| `-e COMPORT=`               | GeoCore port                     |
| `-e LOCATION=`              | Country/City                     |
| `containrrr/watchtower`     | Auto-updater (see [§7](#s7-autoupdate)) |
| `-e DOCKER_API_VERSION=1.44`| Required env for Watchtower      |

---

<a id="s13-troubleshooting"></a>

# 13. Troubleshooting

### Restart a stopped GeoCore

```bash
sudo docker start geocore
```

### It keeps restarting ("TimpiGeoCore stopped. Restarting in 10 sec.")

Almost always a wrong GUID, or the GUID of another NFT type. The reason is written to the log **file**, not to
`docker logs`:

```bash
sudo grep -h "not found" /var/timpi/GeoCore/logs/*.txt | tail -3
```

`GeoCore not found!! Please make sure this node is registered.` means Timpi doesn't know this GUID as a GeoCore.
Copy the GUID of your **GeoCore** NFT from [My Nodes](https://timpi.se/my-nodes.html) and run the install script
again ([§6.1](#s6-1-auto)).

### DNS issues

The first log line shows which DNS servers the node uses:

```bash
sudo docker logs geocore 2>&1 | grep "^DNS:"
```

* `DNS: using … (from ns1/ns2.timpi.com)` — normal.
* `DNS: using … (built-in fallback (lookup failed))` — the lookup failed at startup, so the node used Timpi's known
  addresses instead. It still works; check the machine's internet/DNS and restart the container.

```bash
sudo docker exec geocore cat /etc/resolv.conf
```

### Disk full / node Paused

```bash
df -h /var/lib/docker
sudo docker logs geocore 2>&1 | grep "disk guard" | tail -5
```

> GeoCore keeps waiting pages inside its container, so the disk that counts is the one that holds Docker
> (`/var/lib/docker`), not `/var/timpi`. On most machines both are the same disk.

See [§11.1](#s11-1-disk). Free up space on the machine; GeoCore goes back to `Running` by itself.

### Change the port, GUID or location

Run the install script again ([§6.1](#s6-1-auto)) with the new values; it replaces the container `geocore`. A new
port must be opened too ([§6.3](#s6-3-port)). Keep the GUID your NFT already has — don't create a new one.

### Stop or remove a GeoCore

```bash
sudo docker stop geocore     # stop (start again with: sudo docker start geocore)
sudo docker rm geocore       # remove the container; its data in /var/timpi stays
```

Running other Timpi nodes on the machine? Leave the `watchtower` container — it updates them too.

### Clean Slate / full reset (only when needed)

Use this **only** to clean up broken or duplicate setups (e.g. leftover randomly-named containers like
`epic_satoshi`). It removes **every** GeoCore container and image on the machine, so afterwards you reinstall
them all:

```bash
# Stop & remove all GeoCore containers
sudo docker rm -f $(sudo docker ps -a --filter "ancestor=timpiltd/timpi-geocore" -q) 2>/dev/null

# Remove all GeoCore images
sudo docker rmi -f $(sudo docker images "timpiltd/timpi-geocore" -q) 2>/dev/null

# (Optional) deep cleanup of dangling docker bits
sudo docker image prune -f
```

> Your node data in `/var/timpi` is not removed, and you don't need to. Your GUID stays the same — reinstall
> with the GUID shown on [My Nodes](https://timpi.se/my-nodes.html).

After a reset, reinstall via [§6](#s6-install).

---

<a id="s14-check"></a>

# 14. Check Your Node

* **[My Nodes](https://timpi.se/my-nodes.html)** — sign in with Keplr to see every node in your wallet: night-by-night
  uptime for this month, version, region and GUID. Click a node and **Check now** to test it right away.
* **Discord** — `/geocore` with your GUID and port checks your GeoCore from outside: status, version, inbound port
  and DNS. See [NodeCheckers](../NodeCheckers/NodeCheckers.md#geocore).

---

<a id="s15-community"></a>

# 15. Community & Support

* **Help with your node (Discord):** [#nodes-troubleshooting](https://discord.com/channels/946982023245992006/1286644898266873917)
* **Support tickets:** <https://discord.com/channels/946982023245992006/1179427377844068493>
* **Your nodes and GUIDs:** <https://timpi.se/my-nodes.html>
