#!/usr/bin/bashio

JSONSOURCE="/data/options.json"
mapfile -t arr < <(jq -r 'keys[]' "${JSONSOURCE}")
for KEY in "${arr[@]}"; do
    if bashio::config.has_value "$KEY"; then
        VALUE=$(bashio::config "$KEY")
        export "$KEY=$VALUE"
    fi
done

CONFIGPATH="/config/custom.sh"

if [ ! -f $CONFIGPATH ]; then
    cp /custom.sh $CONFIGPATH
fi

chmod +x $CONFIGPATH

mount_is_rw() {
    # true if $1 is mounted read-write somewhere over the target
    grep -qs " $1 .* rw" /proc/mounts
}

# ---------- 1. /proc/sys : writable procfs for libnetwork ----------
# libnetwork writes /proc/sys/net/ipv6/conf/*/disable_ipv6 when wiring
# container interfaces. The add-on inherits a ro /proc/sys, so shadow it
# with a fresh, private proc mount.
if ! mount_is_rw /proc/sys; then
    mkdir -p /var/run/procfix
    mount -t proc none /var/run/procfix 2>/dev/null
    mount --bind /var/run/procfix/sys /proc/sys 2>/dev/null \
        && echo "[run.sh] /proc/sys shadowed (rw)" \
        || echo "[run.sh] WARN: /proc/sys still ro — bridge IPv6 setup may fail"
fi

# ---------- 2. /sys/fs/cgroup : writable cgroup2 for dockerd ----------
# The add-on sees a ro cgroup2 mount (created in a parent mount namespace,
# invisible to /proc/mounts, hence un-remountable). Mount a fresh cgroup2
# at the *same cgroup position in the hierarchy* and bind it over.
if ! mount_is_rw /sys/fs/cgroup; then
    mkdir -p /run/cg2
    if mount -t cgroup2 none /run/cg2 2>/dev/null; then
        mount --bind /run/cg2 /sys/fs/cgroup \
            && echo "[run.sh] /sys/fs/cgroup shadowed (rw)" \
            || echo "[run.sh] WARN: cgroup shadow failed"
    else
        echo "[run.sh] WARN: fresh cgroup2 mount failed — dockerd cannot manage cgroups"
    fi
fi

# Optional sanity gate: warn if the memory controller never gets delegated
# (host must enable it: echo +memory > .../cgroup.subtree_control)
grep -qw memory /sys/fs/cgroup/cgroup.controllers 2>/dev/null \
    || echo "[run.sh] NOTE: memory controller not delegated — 'coder stat mem' will fall back to host values"

sleep 1

mkdir -p /sys/fs/cgroup/leaf
echo $$ > /sys/fs/cgroup/leaf/cgroup.procs          # park THIS shell first
for p in $(cat /sys/fs/cgroup/cgroup.procs); do
  echo "$p" > /sys/fs/cgroup/leaf/cgroup.procs 2>/dev/null
done

echo +memory > /sys/fs/cgroup/cgroup.subtree_control


dockerd $INNER_DOCKERD_ARGS &

adduser coder docker

# ============================================================
# Container save/restore: remembers what was running when the
# add-on stopped, and restarts exactly those at next boot.
# Place: RESTORE part early (before dockerd start) — SAVE part
# registered as a trap so it fires on add-on shutdown.
# ============================================================

CONTAINER_LIST=/config/running-containers.lst

# ---------- SAVE (runs on SIGTERM/SIGINT = add-on stopping) ----------
save_running_containers() {
    # only if the daemon is actually alive to ask
    if docker info >/dev/null 2>&1; then
        # running container IDs, one per line
        docker ps -q > "$CONTAINER_LIST.tmp" 2>/dev/null
        mv "$CONTAINER_LIST.tmp" "$CONTAINER_LIST"
        echo "[run.sh] saved $(wc -l < "$CONTAINER_LIST") running containers"
    else
        echo "[run.sh] dockerd not running at shutdown; list not updated"
    fi
}

trap save_running_containers TERM INT

# ---------- RESTORE (runs at boot, BEFORE dockerd — but needs dockerd,
# ---------- so in practice place this AFTER dockerd has started) ------
restore_containers() {
    [ -f "$CONTAINER_LIST" ] || { echo "[run.sh] no saved list; skipping restore"; return; }
    for cid in $(cat "$CONTAINER_LIST"); do
        # start only if it exists and isn't already running (idempotent)
        state=$(docker inspect -f '{{.State.Status}}' "$cid" 2>/dev/null)
        case "$state" in
            running)  echo "[run.sh] $cid already running" ;;
            exited|created) docker start "$cid" >/dev/null 2>&1 \
                && echo "[run.sh] restored $cid" \
                || echo "[run.sh] WARN: failed to start $cid" ;;
            *) echo "[run.sh] $cid gone (state: ${state:-absent}); skipping" ;;
        esac
    done
}

chown -R 1000:1000 /config

until docker info >/dev/null 2>&1; do sleep 1; done
restore_containers


exec $CONFIGPATH &
wait $!
