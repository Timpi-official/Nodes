#!/bin/bash
# Timpi GeoCore install script.
# Safe to run again: if a container named 'geocore' exists, its port, GUID and location are offered as defaults.

IMAGE="timpiltd/timpi-geocore:latest"
NAME="geocore"
GUID_RE='^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
WT_NAMES="geocore geocore2 geocore3 geocore4 guardian1 guardian2 guardian3 guardian4 timpi-collector timpi-collector-1 timpi-collector-2 timpi-collector-3 timpi-collector-4 timpi-collector-5 timpi-collector-test"

echo
echo "Timpi GeoCore setup"
echo "-------------------"

# Current settings of an existing 'geocore' container, offered as defaults
OLD_PORT=""; OLD_GUID=""; OLD_LOCATION=""
if sudo docker inspect "$NAME" >/dev/null 2>&1; then
  while IFS='=' read -r key value; do
    case "$key" in
      COMPORT)  OLD_PORT="$value" ;;
      GUID)     OLD_GUID="$value" ;;
      LOCATION) OLD_LOCATION="$value" ;;
    esac
  done < <(sudo docker inspect "$NAME" --format '{{range .Config.Env}}{{println .}}{{end}}')
  echo
  echo "Found an existing GeoCore container '$NAME'. Press Enter to keep a value shown in [brackets]."
fi

# Port: a whole number from 1 to 65535 (leading zeros are read as decimal)
DEF_PORT="${OLD_PORT:-4013}"
echo
echo "Port for GeoCore"
while :; do
  read -r -p "Port [$DEF_PORT]: " INPUT
  INPUT="${INPUT:-$DEF_PORT}"
  if [[ "$INPUT" =~ ^[0-9]{1,5}$ ]] && (( 10#$INPUT >= 1 && 10#$INPUT <= 65535 )); then
    GEOCORE_PORT=$((10#$INPUT))
    break
  fi
  echo "  The port must be a number from 1 to 65535."
done

# GUID
echo
echo "GUID of your GeoCore NFT (find or create it at https://timpi.se/my-nodes.html)"
while :; do
  read -r -p "GUID${OLD_GUID:+ [$OLD_GUID]}: " INPUT
  INPUT=$(printf '%s' "$INPUT" | tr -d '[:space:]')
  GUID="${INPUT:-$OLD_GUID}"
  [[ "$GUID" =~ $GUID_RE ]] && break
  echo "  That is not a GUID. A GUID looks like 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d. Copy it from My Nodes."
done

# Location: Country/City
OLD_COUNTRY=""; OLD_CITY=""
if [[ "$OLD_LOCATION" == */* ]]; then
  OLD_COUNTRY="${OLD_LOCATION%%/*}"
  OLD_CITY="${OLD_LOCATION#*/}"
fi
echo
echo "Where does this server run? For a rented server or VPS: the country and city of its data center."
COUNTRY=""; CITY=""
while [[ -z "${COUNTRY// }" ]]; do
  read -r -p "Country (e.g. Sweden, Germany, United States)${OLD_COUNTRY:+ [$OLD_COUNTRY]}: " COUNTRY
  COUNTRY="${COUNTRY:-$OLD_COUNTRY}"
done
while [[ -z "${CITY// }" ]]; do
  read -r -p "City (e.g. Stockholm, Berlin, New York)${OLD_CITY:+ [$OLD_CITY]}: " CITY
  CITY="${CITY:-$OLD_CITY}"
done
LOCATION="$COUNTRY/$CITY"
echo "Location: $LOCATION"

# Automatic updates (Watchtower)
echo
echo "Automatic updates keep GeoCore on the latest version without manual upgrades."
read -r -p "Enable automatic updates? [Y/n]: " ENABLE_WT
ENABLE_WT="${ENABLE_WT:-Y}"

# Download first: if the download fails, the current node keeps running
echo
echo "Downloading GeoCore (about 0.8 GB on disk)..."
if ! sudo docker pull "$IMAGE"; then
  echo
  echo "ERROR: The download failed. Nothing was changed."
  echo "Check the internet connection and free disk space (df -h /var/lib/docker), then run this script again."
  exit 1
fi

# Start a GeoCore container: start_geocore PORT GUID LOCATION. Prints the container ID; returns 1 if it isn't running.
# No --dns flags: GeoCore 2.1.0+ looks up ns1/ns2.timpi.com itself.
start_geocore() {
  local id
  id=$(sudo docker run -d --name "$NAME" --restart unless-stopped \
    --log-opt max-size=10m --log-opt max-file=3 \
    -p "$1:$1" \
    -v /var/timpi:/var/timpi \
    -e COMPORT="$1" \
    -e GUID="$2" \
    -e LOCATION="$3" \
    "$IMAGE")
  if [[ -z "$id" ]] || ! sudo docker ps -q --filter "id=${id}" | grep -q .; then
    sudo docker rm -f "$NAME" >/dev/null 2>&1
    return 1
  fi
  echo "$id"
}

# Replace an existing 'geocore' container. The old one is stopped and kept as 'geocore-previous' until the new one
# runs, so it can be started again unchanged (same image and settings) if the new one fails.
BACKUP="${NAME}-previous"
REPLACED=0
if sudo docker inspect "$NAME" >/dev/null 2>&1; then
  echo
  echo "Replacing the existing container '$NAME'. It is offline for a few seconds; the data in /var/timpi is kept."
  sudo docker rm -f "$BACKUP" >/dev/null 2>&1
  sudo docker stop "$NAME" >/dev/null 2>&1
  if sudo docker rename "$NAME" "$BACKUP" >/dev/null 2>&1; then
    REPLACED=1
  else
    sudo docker rm -f "$NAME" >/dev/null 2>&1
  fi
fi

# Put the previous container back (only if it was kept)
restore_previous() {
  [[ "$REPLACED" == "1" ]] || return 0
  sudo docker rm -f "$NAME" >/dev/null 2>&1
  if sudo docker rename "$BACKUP" "$NAME" >/dev/null 2>&1 && sudo docker start "$NAME" >/dev/null 2>&1; then
    echo "Your previous GeoCore was started again, unchanged."
  else
    echo "Your previous GeoCore could not be started again. Fix the cause and run this script again."
  fi
}

echo
echo "Starting GeoCore..."
START_UTC=$(date -u '+%Y-%m-%d %H:%M:%S')
if ! start_geocore "$GEOCORE_PORT" "$GUID" "$LOCATION" >/dev/null; then
  echo
  echo "ERROR: GeoCore did not start with the new settings. The Docker error is shown above. Usual causes:"
  echo "  - port ${GEOCORE_PORT} is already used by another program or container"
  echo "  - not enough free disk space"
  restore_previous
  echo "Your GUID and the data in /var/timpi are not affected."
  exit 1
fi
# The new container runs: the previous one is no longer needed
[[ "$REPLACED" == "1" ]] && sudo docker rm -f "$BACKUP" >/dev/null 2>&1

# Wait until GeoCore has registered with Timpi, or show why it can't.
# The newest of the two lines decides: a restart after registering still counts as a restart.
echo "Waiting for GeoCore to register with Timpi (up to 2 minutes)..."
START_STATE="unknown"
# check_state: sets START_STATE from the container's state and the newest decisive log line
check_state() {
  local running restarts last
  running=$(sudo docker inspect -f '{{.State.Running}}' "$NAME" 2>/dev/null)
  restarts=$(sudo docker inspect -f '{{.RestartCount}}' "$NAME" 2>/dev/null)
  if [[ "$running" != "true" || "${restarts:-0}" != "0" ]]; then START_STATE="stopped"; return; fi
  last=$(sudo docker logs "$NAME" 2>&1 | grep -E "Node information received from TAP|Restarting in" | tail -1)
  case "$last" in
    *"Restarting in"*) START_STATE="restarting" ;;
    *"received from TAP"*) START_STATE="ok" ;;
    *) START_STATE="unknown" ;;
  esac
}
for _ in $(seq 60); do
  check_state
  [[ "$START_STATE" != "unknown" ]] && break
  sleep 2
done
# Registered: watch 15 more seconds to make sure it stays up
if [[ "$START_STATE" == "ok" ]]; then
  sleep 15
  check_state
fi

case "$START_STATE" in
  ok)
    echo "GeoCore is running and registered with Timpi (port ${GEOCORE_PORT})."
    ;;
  restarting)
    sleep 3
    # Only lines written since this start (log lines begin with "YYYY-MM-DD HH:MM:SS")
    REASON=$(sudo cat /var/timpi/GeoCore/logs/*.txt 2>/dev/null \
      | awk -v t="$START_UTC" 'substr($0,1,19) >= t && /not found|registered/' | tail -1)
    echo
    echo "ERROR: GeoCore stops and restarts, so it is not working yet."
    [[ -n "$REASON" ]] && echo "Reason from the log file: ${REASON}"
    echo "This almost always means the GUID is wrong or belongs to another node type."
    echo "Copy the GUID of your GeoCore NFT from https://timpi.se/my-nodes.html and run this script again."
    echo "Guide: section 13, 'It keeps restarting'."
    ;;
  stopped)
    echo
    echo "ERROR: The GeoCore container stopped. Its last log lines:"
    sudo docker logs --tail 20 "$NAME" 2>&1
    echo "Post these lines in the troubleshooting channel if you can't see the cause (guide section 15)."
    ;;
  *)
    echo "GeoCore is starting, but has not registered with Timpi yet. Check the log in a few minutes:"
    echo "  sudo docker logs --tail 50 ${NAME}"
    ;;
esac

# Automatic updates
WT_STATE="off"
if [[ "$ENABLE_WT" =~ ^[Yy] ]]; then
  echo
  echo "Setting up automatic updates (Watchtower)..."
  # Replaces any existing container named 'watchtower'. It watches the standard Timpi container names below;
  # names that don't exist on this machine are ignored.
  sudo docker rm -f watchtower >/dev/null 2>&1
  # shellcheck disable=SC2086
  if sudo docker run -d --name watchtower --restart unless-stopped \
       --log-opt max-size=10m --log-opt max-file=3 \
       -e DOCKER_API_VERSION=1.44 \
       -v /var/run/docker.sock:/var/run/docker.sock \
       containrrr/watchtower --interval 3600 --cleanup $WT_NAMES >/dev/null; then
    sleep 3
    if sudo docker ps -q --filter "name=^watchtower$" | grep -q .; then
      WT_STATE="on"
    else
      WT_STATE="failed"
    fi
  else
    WT_STATE="failed"
  fi
elif sudo docker inspect watchtower >/dev/null 2>&1; then
  WT_STATE="existing"
fi

# Summary
echo
echo "------------------------------------------------------------"
echo "Container: ${NAME}   Port: ${GEOCORE_PORT}   Location: ${LOCATION}"
case "$WT_STATE" in
  on)
    echo "Automatic updates: ON. Watchtower checks for a new version about once an hour and keeps"
    echo "your GUID, port and data. Its first check is an hour from now, so its log stays quiet until then."
    echo "It updates Timpi containers with the standard names (geocore, geocore2-4, guardian1-4, timpi-collector...)."
    ;;
  failed)
    echo "Automatic updates: NOT running. Watchtower could not start (see above)."
    echo "GeoCore itself is not affected. Run this script again, or see guide section 7."
    ;;
  existing)
    echo "Automatic updates: not changed. An existing 'watchtower' container was left as it is;"
    echo "check guide section 7.2 to see which containers it updates."
    ;;
  *)
    echo "Automatic updates: OFF. Update by running this script again, or turn them on (guide section 7)."
    ;;
esac
echo "------------------------------------------------------------"

echo
echo "Next steps:"
echo "  1. Open TCP port ${GEOCORE_PORT} to this machine: firewall, and your router or cloud provider (guide section 6.3)."
echo "  2. Check that Timpi can reach it: https://timpi.se/my-nodes.html, click your GeoCore, then Check now."
echo
echo "View the logs:   sudo docker logs -f --tail 50 ${NAME}"
echo "Press Ctrl+C to stop viewing the logs. GeoCore keeps running."
echo

case "$START_STATE" in
  restarting|stopped) exit 2 ;;
esac
exit 0
