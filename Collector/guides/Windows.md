# Timpi Collector Node for Windows 10 & 11 (v2)

### The Timpi Collector is part of the decentralized Timpi search network — it crawls and indexes the web, helping to build the world's first community-powered search engine.

By running a Collector, you help Timpi grow its decentralized data network — privately, securely, and without ads or tracking.

This build is a **native Windows program**. It installs a background **Windows service** that starts automatically at boot, restarts itself if it ever crashes, and keeps crawling whether or not you are signed in. A small **Collector window** is included so you can start and stop the node, enter your GUID, set limits and see what it is doing — but you don't need to keep it open for the node to run.

---

<img width="1024" height="576" alt="TimpiCollector" src="https://github.com/user-attachments/assets/8dcd810f-fa30-4912-ac11-c63417ec15bc" />

---

### Table of Contents

* [Installation Guide](#installation-guide)

  * [1. Download the Installer](#step-1-download)
  * [2. Run the Installer](#step-2-run)
  * [3. What the Installer Does Automatically](#step-3-installer-does)
* [Using Timpi Collector](#using-timpi-collector)

  * [4. The Collector Window (Operator UI)](#step-4-window)
  * [5. Viewing Collector Logs](#step-5-logs)
  * [6. Expected Logs — what a healthy node looks like](#step-6-expected-logs)
  * [7. Start, Restart, or Stop the Collector Service](#step-7-service)
  * [8. See Your Nodes and Find Your GUID](#step-8-my-nodes)
  * [9. Register or Retrieve Your GUID](#step-9-register)
  * [10. Updating the Collector](#step-10-updating)
  * [11. What the Collector Reports](#step-11-reports)
* [Troubleshooting](#troubleshooting)
* [Uninstallation Guide](#uninstallation-guide)

  * [Method 1 – Apps & Features](#uninstall-method-1)
  * [Method 2 – Control Panel](#uninstall-method-2)
* [Summary of Key Changes](#summary)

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

**Version:** `2.1.3` (native Windows build)

**Installer type:** Native `.exe` (Windows Program) — installs a Windows service, no Docker required

**Requirements:** Windows 11 (recommended) or Windows 10 (64-bit) · 2 CPU cores · 2 GB RAM · local administrator rights · outbound internet access: HTTP/HTTPS to the open web, and the Timpi network's own ports (such as 4014 and 4113)

> **Windows 11 is recommended.** Microsoft no longer gives Windows 10 security updates, so an up-to-date Windows 11 is the safer place to run a node. The Collector still runs on Windows 10.

**Download:** [timpiwindowscollector-latest.zip](https://github.com/Timpi-official/Nodes/releases/download/collector-windows-channel/timpiwindowscollector-latest.zip) — always the newest Windows Collector
<!-- Draft note: this link and the release page below work only once the release with the tag
     collector-windows-channel exists on Timpi-official/Nodes. It is created at the 2.1.3 release. -->

> The download is a `.zip`. Inside is a single Windows installer, `TimpiCollectorSetup-2.1.3.exe`. The .NET runtime is bundled — you do **not** need to install .NET or anything else first.

---

<a id="installation-guide"></a>
## Installation Guide

<a id="step-1-download"></a>
### 1. Download the Installer

* Click the download link above to save `timpiwindowscollector-latest.zip`.

* **Verify the download before running it.** Open PowerShell in the folder where the file was saved and run:

  ```powershell
  Get-FileHash .\timpiwindowscollector-latest.zip -Algorithm SHA256
  ```

  Compare the result with the **SHA256 published in the release notes** on the
  [Windows Collector release page](https://github.com/Timpi-official/Nodes/releases/tag/collector-windows-channel). They must match exactly.

  If they do not match, delete the file and download it again — do not run it. A mismatch means the
  download was incomplete or the file is not the one we published.

* Extract it using Windows' built-in extractor (right-click → **Extract All…**) or [7-Zip](https://www.7-zip.org/).

* Inside the extracted folder you'll see the installer:

  ```
  TimpiCollectorSetup-2.1.3.exe
  ```

  The release notes also list this installer's own SHA256, if you want to check it too.

---

<a id="step-2-run"></a>
### 2. Run the Installer

1. **Double-click** the installer (e.g. `TimpiCollectorSetup-2.1.3.exe`).

2. Windows will show a **User Account Control (UAC)** prompt asking if you want to allow the app to make changes — click **Yes**. Administrator rights are required because the installer registers a Windows service.

   > If Windows SmartScreen shows a "Windows protected your PC" notice on the unsigned installer, click **More info → Run anyway**. See [Troubleshooting](#troubleshooting) if your antivirus flags it.

3. If you are asked for a folder, keep the suggested one:

   ```
   C:\Program Files\Timpi\Collector
   ```

4. On the **System ID** page, **paste or type your GUID**.

   ![The System ID page with an example GUID](images/windows-setup-guid.png)

   *Your GUID connects this Collector to your Timpi account. You can find it on [My Nodes](#step-8-my-nodes).*
   *When you update, your GUID is filled in automatically. If you leave it blank, the Collector is installed but won't start until you enter a GUID under **Settings** in the Collector window.*

5. Optionally tick **Create a desktop shortcut**.

   *Updating by hand while the Collector window is open? Setup says that `TimpiCollector.UI` is using files that need to be updated. Keep **Automatically close the applications** selected and click **Next**; no restart is needed. Your GUID, limits and page counter are kept, also when you update from 2.0.1.*

6. Click **Install** and wait — it usually finishes in well under a minute.

7. Leave **Launch Timpi Collector** checked on the final page and click **Finish**. The service starts and the Collector window opens.

---

<a id="step-3-installer-does"></a>
### 3. What the Installer Does Automatically

* Installs the Timpi Collector to
  `C:\Program Files\Timpi\Collector`

* Registers a **Windows background service** named **`Timpi Collector`** that:

  * starts automatically at Windows startup (`start= auto`),
  * is watchdogged — the worker is automatically relaunched if it crashes, and Windows' Service Control Manager restarts the host itself on failure (restart after 60 s for the first two failures, then every 5 minutes),
  * can be started and stopped from the Collector window or `services.msc` (both require administrator rights).

* Saves your **GUID** to
  `C:\Program Files\Timpi\Collector\guid.txt`

* Keeps your **settings and page counter** in
  `C:\ProgramData\Timpi\Collector`, so they survive updates

* Installs the **Collector window** (operator UI) and Start Menu shortcuts:

  | Shortcut | Purpose |
  | --- | --- |
  | **Timpi Collector** | Opens the operator window (status, Start/Stop, live log) |
  | **Open Log Folder** | Opens the folder with all log files |
  | **Uninstall Timpi Collector** | Removes the program |

  *(A desktop shortcut for **Timpi Collector** is also created if you ticked that option.)*

* Adds Timpi Collector to Windows **"Apps & Features"** for easy uninstallation.

*Note:* The Collector runs entirely as a background **Windows service**. The window is optional — closing it does **not** stop crawling. From 2.1.3 the Collector installs new versions by itself; see [Updating the Collector](#step-10-updating).

---

<a id="using-timpi-collector"></a>
## Using Timpi Collector

<a id="step-4-window"></a>
### 4. The Collector Window (Operator UI)

Open **Timpi Collector** from the Start Menu (or the desktop shortcut). Because it manages a Windows service, it launches elevated — accept the one UAC prompt.

The window has two pages, **Overview** and **Settings**. **Start** and **Stop** are always at the top, next to the status.

#### Overview

![Overview page while the Collector is running](images/windows-overview.png)

* **Status** — **Running**, **Stopped**, **Starting**, **Stopping** or **Not collecting**.
  **Not collecting** means that the service is on but the Collector can't work right now, for example because the GUID is wrong or the Timpi network can't be reached. It keeps trying on its own; the live log says why.

  ![Overview page with the status Not collecting](images/windows-not-collecting.png)

* **Pages fetched** — every page the Collector has downloaded, your total. **Reset counter** starts the visible number from zero; the total is always kept.
* **Speed** — pages per minute.
* **Workers** — how many are running. It is reported every 5 minutes, so it is empty right after a start.
* **Uptime** — how long the Collector has been running.
* **Pages per minute** — a chart of the last 30 minutes.
* **Live log** — what the node is doing right now. **Open log folder** opens the log files.

#### Settings

![Settings page with an example GUID](images/windows-settings.png)

* **GUID** — paste your GUID and click **Save**. If the Collector is already running, click **Stop** and **Start** to use the new one.
* **Workers** and **Threads** — the most your computer may run. The network decides how many are used, never more than your limit. **0 = automatic**; the highest you can enter is 75 workers and 10 threads. A running Collector picks up a change within about 2 minutes; no restart is needed.
* **Start collecting when this window opens** — on by default.
* **Keep the launcher in the tray when the window is closed** — on by default. Clicking **X** then hides the window instead of closing it.
* **Install Collector updates automatically (recommended)** — on by default. See [Updating the Collector](#step-10-updating).

#### Tray icon

![Menu of the tray icon](images/windows-tray-menu.png)

The icon next to the clock shows whether the Collector is running. **Double-click** it to open the window, or **right-click** for **Show / Start / Stop / Open Log Folder / Quit**. If you don't see it, click the small arrow (**^**) next to the clock.

> **Closing the window or choosing Quit does not stop your node.** The Windows service keeps running in the background. To stop crawling, use **Stop**.

---

<a id="step-5-logs"></a>
### 5. Viewing Collector Logs

The Collector runs silently as a service. You can confirm it's working in any of these ways.

#### Option 1 – The Collector Window (Recommended)

Open **Timpi Collector** and look at the **Live log** on the **Overview** page. It shows the latest lines at once and follows along as the node works.

#### Option 2 – Open the log files directly

Click **Open log folder** in the window (or the **Open Log Folder** Start Menu shortcut). All logs are in one folder:

```
C:\Program Files\Timpi\Collector\logs\
 ├── TimpiCollectorLogs<date>.log   ← Main log (what the Collector is doing)
 ├── collector.err<date>.log        ← Starts, stops and crashes
 └── update<date>.log               ← Update checks
```

Each installed update also leaves `update-setup-<version>.log` there.

Old log files are removed automatically. The main log keeps at most 7 files of 20 MB each.

*Updated from 2.0.x? Your older `TimpiCollectorLogs` files are still in `C:\Program Files\Timpi\Collector`.*

#### Option 3 – Follow the log in PowerShell

```powershell
Get-ChildItem "C:\Program Files\Timpi\Collector\logs\TimpiCollectorLogs*.log" | Sort-Object LastWriteTime | Select-Object -Last 1 | Get-Content -Tail 50 -Wait -Encoding UTF8
```

Press **Ctrl + C** to stop watching.

---

<a id="step-6-expected-logs"></a>
### 6. Expected Logs — what a healthy node looks like

A healthy start looks like this (your GUID, server and numbers will differ):

```
2026-12-19 23:54:14.324 +01:00 [INF] Collector 2.1.3 was started on Microsoft Windows 10.0.19045 (data folder C:\ProgramData\Timpi\Collector, logs in C:\Program Files\Timpi\Collector\logs)
2026-12-19 23:54:15.311 +01:00 [INF] Currently on version 2.1.3, logging level Information
2026-12-19 23:54:15.840 +01:00 [INF] Connected to coordinator http://tap14.timpi.network:4014 as 1a2b3c4d…
2026-12-19 23:54:15.842 +01:00 [INF] Workers set by the coordinator: 2
2026-12-19 23:54:15.843 +01:00 [INF] Threads per worker set by the coordinator: 2
```

After that the log is quiet on purpose. You get **one summary every 5 minutes**:

```
2026-12-19 23:59:15.890 +01:00 [INF] Last 5 min: 3 domains (+1 skipped, no DNS), 96 pages crawled, 59 pages delivered in 2 uploads; workers 2/2; upload queue empty
```

| Part | Meaning |
| --- | --- |
| `domains` | Websites finished in those 5 minutes. `0 domains` is normal while pages are still crawled: large sites take longer. `skipped, no DNS` are names that do not resolve right now, also normal |
| `pages crawled` | Pages kept. Empty pages and duplicates are left out, so this is lower than **Pages fetched** in the window |
| `pages delivered` | Pages sent to the Timpi network. They are sent in batches, so the number differs from pages crawled |
| `workers 2/2` | Workers running / workers wanted |
| `upload queue` | Pages waiting to be sent. `empty` is best; a short queue now and then is normal |

**Other normal lines:**

* `Workers: your MaxWorkers limit (N) caps it` / `Threads per worker: your MaxThreads limit (N) caps it` — your own limit from **Settings** is in use. Without a limit of your own, the line says `the built-in maximum (75)` for workers or `the built-in maximum (10)` for threads.
* `GeoCore <server> is busy (429) since <time>; sending to <other server> meanwhile` — the server that receives your pages is busy. Your pages go to another one in the meantime; nothing is lost.
* `GeoCore <server> accepts uploads again after <N> min` — that server is back.
* `… uploads interrupted (network, retried)` — the connection dropped during an upload. Nothing is lost; the pages are sent again.
* `Collector stopping (service stop requested)` — you, an update or Windows stopped the Collector.

Only the first 8 characters of your GUID are written to the log.

**What you should NOT see on a healthy node:** repeated red lines in the live log, or `FATAL` in `collector.err`. If you do, see [Troubleshooting](#troubleshooting).

---

<a id="step-7-service"></a>
### 7. Start, Restart, or Stop the Collector Service

You have three equivalent ways to control the node.

**A. From the Collector window** — use the **Start** / **Stop** buttons, or the tray icon menu.

**B. From the Services app:**

1. Press **Start**, type **Services**, and open the **Services** app.
2. Find **Timpi Collector** in the list.
3. Right-click to **Start**, **Stop**, or **Restart** it.

**C. From an elevated Command Prompt / PowerShell:**

```cmd
sc start "Timpi Collector"
sc stop  "Timpi Collector"
sc query "Timpi Collector"
```

A running node reports `STATE : 4  RUNNING`.

*Tip — turning up the logging.* The log level is stored in
`C:\ProgramData\Timpi\Collector\CollectorSettings.json`, next to your limits:

```json
"LogLevel": "Information"
```

Valid values, quietest to noisiest: `Error`, `Warning`, `Information` (default), `Debug`, `Verbose`.
Change only that word, restart the service, and put it back to `Information` afterwards — `Debug` and
`Verbose` fill the log quickly.

Don't delete this file or leave it invalid: it also holds your limits.

---

<a id="step-8-my-nodes"></a>
### 8. See Your Nodes and Find Your GUID

**[My Nodes](https://timpi.se/my-nodes.html)** — sign in with the wallet that holds your Collector NFT. Keplr asks you to sign a short sign-in message; it is not a transaction, costs nothing and moves no funds. Click your node to copy its GUID, or create one if the NFT has none yet. **Check now** tests it right away.

You change the limits for workers and threads in the Collector window, under **Settings**.

---

<a id="step-9-register"></a>
### 9. Register or Retrieve Your GUID

If you haven't set up your node yet, register to get your GUID here:

**Guide:** [Register Your Timpi Node (GUID Setup)](https://github.com/Timpi-official/Nodes/blob/main/Registration/RegisterNodes.md)

Your GUID is shown on **[My Nodes](https://timpi.se/my-nodes.html)**. You normally enter it once during installation and it's saved automatically to `guid.txt`.

**To change the GUID later:** open the Collector window, go to **Settings**, paste the new GUID and click **Save**. Then click **Stop** and **Start** to use it.

---

<a id="step-10-updating"></a>
### 10. Updating the Collector

**From 2.1.3 the Collector updates itself.** It checks for a new version every 6 hours and downloads it in the background.

An update is only installed if it is **signed with Timpi's key** and the installer matches the SHA256 in that signed file. Anything else is ignored, and `update<date>.log` says `REJECTED`.

What happens when an update is ready depends on the Collector window:

| Window | What happens |
| --- | --- |
| Closed (or **Quit** from the tray) | The service installs the update. The Collector stops for about a minute and starts again by itself. |
| Hidden in the tray | The window installs the update and goes back to the tray. |
| Open on screen | Nothing is installed while you use it. The window says *"Version … is downloaded & verified. It installs itself when you close this window."* |

Your **GUID, limits and page counter are kept**. If an automatic install fails three times, the window asks you to click **Install & restart** instead.

**To turn it off:** untick **Install Collector updates automatically (recommended)** under **Settings**. The Collector still downloads and checks new versions. The window then shows *"Version … is ready to install (downloaded & verified)"*, and nothing is installed until you click **Install & restart**.

`update<date>.log` shows every check. `update-setup-<version>.log` shows each install. Both are in the [log folder](#step-5-logs).

**Coming from 2.0.x or a 2.1.0 or 2.1.1 test build, or prefer to do it by hand?**

1. Download the newest version as in [step 1](#step-1-download) and verify its SHA256.
2. Run it. You do not need to uninstall or stop anything first: the installer stops the old version, replaces it and starts the new one.
3. Your **GUID, limits and page counter are kept**. The GUID is pre-filled, so just click through.

Older versions cannot update themselves to 2.1.3, so this is needed once. After that, updates are automatic.

If you cancel the installer halfway, the version you had is started again.

**If the window says `Not collecting` after an update, run the Timpi Collector setup again.** This usually means an antivirus stopped the new version. Allow it first, see [Antivirus](#troubleshooting-antivirus).

---

<a id="step-11-reports"></a>
### 11. What the Collector Reports

The Collector's job is to send crawled pages, and which domains are finished, to a GeoCore. In addition it sends the Timpi network a few figures about its own health: version and build, the platform (`windows`), running workers, pages crawled, delivered and dropped, the size of the upload queue, and the address of a busy GeoCore. These figures contain no domains and no text from your log.

---

<a id="troubleshooting"></a>
## Troubleshooting

<a id="troubleshooting-antivirus"></a>
**Antivirus (Avast, AVG, Windows Defender) blocks the installer or `TimpiCollector.exe`.**
The executables are single-file, self-contained .NET binaries and are currently **unsigned**, which some antivirus engines flag as a false positive. Avast and AVG are the most common: they can block the setup itself, or quarantine `TimpiCollector.exe` after it is installed. Defender sometimes flags it with its `idp.helu.*` heuristic. Code-signing is planned to remove this friction.

<!-- Draft note: the test start, the message below and the "not tried again" line are 2.1.3 behaviour.
     Publish this part together with 2.1.3, not with 2.1.1.
     TODO before release: new windows-not-collecting.png and windows-settings.png from 2.1.3 (tile "Pages fetched", v2.1.3). -->
The setup tries the new version **before** it stops the one you have. If the antivirus blocks it, the setup stops with a message like this, and your Collector keeps running unchanged:

![The setup stops because an antivirus blocked the new version](images/windows-blocked-preparing.png)

To fix it:

1. Check that the download is genuine: compare its SHA256 with the release notes, as in [step 1](#step-1-download).
2. Open your antivirus and find the blocked file under **Quarantine** (or the list of blocked threats).
3. Restore it and allow **that one file**. Only if that does not help, add an exception for the install folder `C:\Program Files\Timpi\Collector`. Keep in mind that a folder exception also hides anything else placed in that folder.
4. Run the Timpi Collector setup again.

If an automatic update was blocked, the Collector window says so, and the same version is not tried again by itself. Allow it in the antivirus, then click **Install & restart**. If the window says `Not collecting` after an update, run the Timpi Collector setup again.

**The Collector window won't open / closes immediately.**
The window requires administrator rights. Approve the UAC prompt when it appears. If you launched it without elevation and nothing happened, right-click the shortcut → **Run as administrator**.

**Service is installed but won't stay running / status stays "Stopped".**
Open the newest `collector.err<date>.log` in `C:\Program Files\Timpi\Collector\logs`. A line like `[host] FATAL: installation is corrupt — TimpiCollector.exe is missing` means the install is incomplete — re-run the installer to repair it. Also make sure a GUID is entered under **Settings**; without one the Collector cannot start. If the log says `the GUID is not in a valid format`, see below.

**The status says `Not collecting`, and the log says `The coordinator does not know this node` or `check the GUID`.**
The GUID is mistyped, or the node is not registered yet. The Collector keeps trying on its own, so a line that goes away again needs no action. If it stays: compare the GUID under **Settings** with the one on [My Nodes](#step-8-my-nodes), correct it, click **Save**, then **Stop** and **Start**.

![A line in the live log when the GUID is not registered](images/windows-log-error.png)

**The log says `the GUID is not in a valid format`.**
Something is missing or wrong in the GUID. It has 36 characters: groups of 8-4-4-4-12 letters and digits with hyphens between them. Copy all of it again, paste it under **Settings**, click **Save**, then **Stop** and **Start**.

**The log says `guid.txt is empty or damaged`.**
This can happen after a power cut. Open the Collector window: if it still remembers your GUID, it restores the file and starts the Collector on its own. If the GUID box under **Settings** is empty, or the live log keeps repeating the message, paste your GUID there and click **Save**. The Collector then starts by itself within 5 minutes; click **Stop** and then **Start** if you don't want to wait. Until then the status says **Not collecting**. The page counter in the window may also start again from 0.

**The log says `WARNING: collector stopped unexpectedly`.**
The Collector crashed and was restarted automatically. A single line is nothing to worry about. If it keeps coming back, contact support and include the log files.

**An update is not installed.**
Open the newest `update<date>.log` in the [log folder](#step-5-logs). `REJECTED` means the update was not signed with Timpi's key, so it was ignored on purpose. Otherwise close the Collector window, or click **Install & restart** if the window offers it.

**Node runs but shows no rewards / doesn't appear online.**
Confirm that the GUID under **Settings** matches the one on [My Nodes](#step-8-my-nodes), and that a firewall isn't blocking outbound traffic to the Timpi network. The log should show `Connected to coordinator`.

---

<a id="uninstallation-guide"></a>
## Uninstallation Guide

You can uninstall the Timpi Collector just like any other Windows app. Uninstalling stops and removes the Windows service, deletes the program files, and removes the shortcuts.

<a id="uninstall-method-1"></a>
### Method 1 – Apps & Features

1. Open **Start → Settings → Apps → Installed Apps**
2. Search for **Timpi**
3. Click **⋯ → Uninstall** next to **Timpi Collector**

<a id="uninstall-method-2"></a>
### Method 2 – Control Panel

1. Press `Windows + R` → type `control` → press **Enter**
2. Go to **Programs → Uninstall a Program**
3. Find **Timpi Collector**
4. Right-click → **Uninstall**

This removes:

* All program files, including `guid.txt` and the logs
* The background **Timpi Collector** service
* The Start Menu (and desktop) shortcuts

Your settings and page counter stay in `C:\ProgramData\Timpi\Collector`, so a later reinstall continues where you left off. Delete that folder yourself if you want to remove everything.

---

<a id="summary"></a>
## Summary of Key Changes

| Feature | Description |
| --- | --- |
| **Native Windows service** | Runs headless in the background via the Windows Service Control Manager; auto-starts at boot and self-restarts on crash |
| **Collector window** | Status, pages fetched, speed, limits and live log — closing it does not stop the node |
| **GUID prompt** | Enter or paste your GUID during installation; changeable later from the window or `guid.txt` |
| **Self-contained** | .NET 10 runtime bundled — no separate .NET install required |
| **Automatic updates** | New versions install by themselves, only when signed with Timpi's key; never while the window is open on screen. Can be turned off under **Settings** |
| **Busy GeoCore** | When one GeoCore is busy, pages go to another one meanwhile |
| **Install path** | `C:\Program Files\Timpi\Collector` |
| **Settings and counter** | `C:\ProgramData\Timpi\Collector` — kept across updates |
| **Logs** | All in `C:\Program Files\Timpi\Collector\logs` |
| **My Nodes** | See your nodes, their GUIDs and whether they are online |
| **GUID Registration** | Register and view your GUID at [RegisterNodes.md](https://github.com/Timpi-official/Nodes/blob/main/Registration/RegisterNodes.md) |
