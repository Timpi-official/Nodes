# Timpi Collector — Docker

**This is the recommended way to run a Collector on Linux.** For Windows there is a native build, see [Other install paths](#other-install-paths).

**[Linux Docker Collector Guide](https://github.com/Timpi-official/Nodes/blob/main/Collector/guides/LinuxDocker.md)**

---

## What a Collector does

Collectors are the network's "workers": they crawl the web and collect information about websites and their
pages, which Guardians then store and the search engine serves. They stay invisible to front-end services,
which keeps them secure — and they need **no inbound port**, so there's nothing to forward on your router.

## What you need

* A machine with Docker (Ubuntu is what the guide covers)
* Your **GUID** from [My Nodes](https://timpi.se/my-nodes.html): sign in with the wallet that holds your Collector NFT

That's it. No GPU, no static IP, no open ports.

## Keeping it updated

The Collector does **not** update itself. Run **Watchtower** once and it stays current automatically — one
Watchtower covers every Timpi node on the machine. See
[§8 of the guide](https://github.com/Timpi-official/Nodes/blob/main/Collector/guides/LinuxDocker.md#autoupdate).

Running a Collector from before 2.1.1? Recreate it **once** with the new start command, and your limits and page
counter survive every later update. See
[Coming from an older version](https://github.com/Timpi-official/Nodes/blob/main/Collector/guides/LinuxDocker.md#migrate).

## Checking it works

* **In Discord:** `/collector <your-guid>` — see [Node Checkers](https://github.com/Timpi-official/Nodes/blob/main/NodeCheckers/NodeCheckers.md)
* **On the web:** [My Nodes](https://timpi.se/my-nodes.html) — sign in with Keplr, click your Collector, then **Check now**
* **On the machine** — the check that actually matters, is it crawling:
  ```bash
  sudo docker logs timpi-collector --since 20m | grep "Last 5 min" | tail -3
  ```
  Pages crawled and delivered above 0 means work is flowing. A Collector can be "running" and still fetch nothing.

## Being a good citizen on the web

Since 2.1.0 the Collector follows each site's `robots.txt` (RFC 9309) under the name **`Timpibot`**: it skips
pages a site disallows, respects `Crawl-delay`, and uses the site's sitemaps. If a site's `robots.txt` cannot be
read right now (server error, rate limit, unreachable), that domain is skipped and tried again later. Site owners
who want to limit Timpi can add a `User-agent: Timpibot` group.

## Other install paths

* **[Native Linux (systemd)](https://github.com/Timpi-official/Nodes/blob/main/Collector/legacy/LinuxNative-retired.md)** — retired, no longer updated. Migrate to Docker.
* **[Windows](https://github.com/Timpi-official/Nodes/blob/main/Collector/guides/Windows.md)** — native build, installs as a Windows service. From 2.1.1 it installs new versions by itself, only when they are signed with Timpi's key.
* **[Flux](https://github.com/Timpi-official/Nodes/blob/main/FluxDeployment/CollectorFluxDeployment.md)** — deploy on FluxCloud/FluxEdge.

---

**Built by the Timpi community**
Powering a free, decentralized internet
