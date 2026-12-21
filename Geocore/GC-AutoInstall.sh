#!/bin/bash

echo -e "\n🌐 Timpi GeoCore Setup Script"

# 🔌 Prompt for GeoCore Port (asked again until it is a number from 1 to 65535)
echo -e "\n➡️ Enter the port for GeoCore (Default: 4013)"
while :; do
  read -p "GeoCore Port: " GEOCORE_PORT
  GEOCORE_PORT=${GEOCORE_PORT:-4013}
  [[ "$GEOCORE_PORT" =~ ^[0-9]+$ ]] && (( GEOCORE_PORT >= 1 && GEOCORE_PORT <= 65535 )) && break
  echo "   ⚠️ The port must be a number from 1 to 65535."
done

# 🆔 Prompt for GUID (asked again until it looks like a GUID)
echo -e "\n🆔 Enter your GUID (find or create it at https://timpi.se/my-nodes.html)"
while :; do
  read -p "GUID: " GUID
  GUID=$(echo "$GUID" | tr -d '[:space:]')
  [[ "$GUID" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]] && break
  echo "   ⚠️ That is not a GUID. It looks like 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d — copy it from My Nodes."
done

# 📍 Prompt for location (Country/City)
unset COUNTRY CITY LOCATION
echo -e "\n📍 Where does this server run? (Rented server/VPS: the country and city of its data center)"
while [[ -z "${COUNTRY// }" ]]; do
  read -p "🌍 Country (Example: Sweden, Germany, United States): " COUNTRY
done
while [[ -z "${CITY// }" ]]; do
  read -p "🏙️ City (Example: Stockholm, Berlin, New York): " CITY
done
LOCATION="$COUNTRY/$CITY"
echo -e "\n✅ Location set to: $LOCATION"

# 🔄 Ask about automatic updates (Watchtower)
echo -e "\n🔄 Automatic updates keep your GeoCore on the latest version — no manual upgrades."
read -p "Enable automatic updates? [Y/n]: " ENABLE_WT
ENABLE_WT=${ENABLE_WT:-Y}
# Tracks whether Watchtower ACTUALLY started — the summary used to report the
# operator's answer instead, so it said "Auto-updates: ON" even when the start failed.
WT_STARTED=0
WT_LABEL=""
if [[ "$ENABLE_WT" =~ ^[Yy] ]]; then
  WT_LABEL="-l com.centurylinklabs.watchtower.enable=true"
fi

# ⬇️ Download the image FIRST, so a failed download never leaves you without a running node
echo -e "\n⬇️ Downloading GeoCore (about 2.2 GB on disk)..."
if ! sudo docker pull timpiltd/timpi-geocore:latest; then
  echo -e "\n❌ The download failed — nothing was changed. Check the internet connection and free disk"
  echo -e "   space (df -h), then run this script again."
  exit 1
fi

# 🧹 Replace an existing 'geocore' container (clean re-runs; your GUID and data in /var/timpi stay)
if sudo docker ps -a -q --filter "name=^geocore$" | grep -q .; then
  echo -e "♻️ Replacing your existing container 'geocore' (its data in /var/timpi is kept)."
fi
sudo docker rm -f geocore >/dev/null 2>&1

# 🐳 Run GeoCore Docker container
# No --dns flags: GeoCore 2.1.0+ looks up ns1/ns2.timpi.com at startup and uses them (first log line "DNS: using ...").
echo -e "\n🚀 Launching GeoCore container..."
CONTAINER_ID=$(sudo docker run -d --name geocore --restart unless-stopped \
  --log-opt max-size=10m --log-opt max-file=3 \
  ${WT_LABEL} \
  -p ${GEOCORE_PORT}:${GEOCORE_PORT} \
  -v /var/timpi:/var/timpi \
  -e COMPORT=${GEOCORE_PORT} \
  -e GUID="${GUID}" \
  -e LOCATION="${LOCATION}" \
  timpiltd/timpi-geocore:latest)

# Never claim success we haven't verified. Without this the script printed
# "✅ GeoCore is now running" and "setup complete" even when docker run had failed
# and nothing existed — the operator walks away believing they have a node.
if [[ -z "$CONTAINER_ID" ]] || ! sudo docker ps -q --filter "id=${CONTAINER_ID}" | grep -q .; then
  echo -e "\n❌ GeoCore did NOT start — nothing is running."
  echo -e "   The Docker error is printed above. The usual causes are:"
  echo -e "     • port ${GEOCORE_PORT} is already used by something else"
  echo -e "     • not enough disk space"
  # The failed run leaves a half-created husk behind, and the rm -f above already
  # removed any previous container — say so instead of implying nothing changed.
  sudo docker rm -f geocore >/dev/null 2>&1
  echo -e "   ⚠️ If you had a GeoCore before, it has been replaced and is not running."
  echo -e "   Fix the cause above and re-run this script — your GUID and data are untouched."
  exit 1
fi

echo -e "\n✅ GeoCore is now running on port ${GEOCORE_PORT}"
echo -e "🧾 Container ID: ${CONTAINER_ID}"

# 🔄 Set up Watchtower if auto-updates were enabled
if [[ "$ENABLE_WT" =~ ^[Yy] ]]; then
  echo -e "\n🔄 Enabling automatic updates (Watchtower)..."
  # Name-based, matching every guide and announcement — NOT --label-enable.
  # This replaces any existing Watchtower, so it must cover what the previous one did:
  # an operator who set theirs up from an announcement has UNLABELLED containers, and a
  # --label-enable Watchtower silently covers none of them (verified: Scanned 3 -> 0).
  # Names that aren't running are ignored, so one list is safe for everyone.
  sudo docker rm -f watchtower >/dev/null 2>&1
  if sudo docker run -d --name watchtower --restart unless-stopped \
    --log-opt max-size=10m --log-opt max-file=3 \
    -e DOCKER_API_VERSION=1.44 \
    -v /var/run/docker.sock:/var/run/docker.sock \
    containrrr/watchtower --interval 3600 --cleanup \
    geocore geocore2 geocore3 geocore4 \
    guardian1 guardian2 guardian3 guardian4 \
    timpi-collector timpi-collector-1 timpi-collector-2 timpi-collector-3 \
    timpi-collector-4 timpi-collector-5 timpi-collector-test >/dev/null; then
    WT_STARTED=1
    echo -e "✅ Watchtower active — this GeoCore and every other Timpi node on this machine will auto-update on new releases."
  else
    echo -e "⚠️ Could not start Watchtower — GeoCore still runs; you can enable auto-updates later (see guide §7)."
  fi
else
  echo -e "\nℹ️ Automatic updates skipped. You can enable them later (see guide §7)."
fi

# 📋 Summary
echo -e "\n────────────────────────────────────────────"
echo -e "📦 GeoCore setup complete (container: geocore, port ${GEOCORE_PORT})."
if [[ "$WT_STARTED" == "1" ]]; then
  echo -e "🔄 Auto-updates: ON. Watchtower checks Docker Hub about once an hour and updates"
  echo -e "   this node automatically when Timpi releases a new version (your GUID, port and"
  echo -e "   data are kept)."
  echo -e "   Its first check is an hour from now, so its log stays quiet until then."
elif [[ "$ENABLE_WT" =~ ^[Yy] ]]; then
  echo -e "⚠️ Auto-updates: OFF — you asked for them, but Watchtower could not start (see above)."
  echo -e "   Your GeoCore runs fine. Re-run this script to try again."
else
  echo -e "🔄 Auto-updates: OFF. Upgrade manually per the guide, or re-run this script and"
  echo -e "   choose Yes to turn on automatic updates."
fi
echo -e "────────────────────────────────────────────"

# 👉 What to do next
echo -e "\n👉 Next steps:"
echo -e "   1. Open TCP port ${GEOCORE_PORT} to this machine (firewall, and your router or cloud provider) — guide §6.3."
echo -e "   2. Check that Timpi can reach it: https://timpi.se/my-nodes.html → your GeoCore → Check now,"
echo -e "      or /geocore in Discord with your GUID and port ${GEOCORE_PORT}."

# 📄 Show how to check logs
echo -e "\n📡 To view the logs:"
echo -e "    \033[1msudo docker logs -f --tail 50 geocore\033[0m"
echo -e "🧠 Press \033[1mCtrl + C\033[0m to stop viewing the logs — GeoCore keeps running.\n"
