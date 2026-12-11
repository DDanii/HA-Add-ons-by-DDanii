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

chown -R 1000:1000 /config

exec $CONFIGPATH
