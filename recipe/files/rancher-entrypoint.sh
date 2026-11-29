#!/bin/bash
# ReadyStack ENTRYPOINT of readystack/rancher. Upstream's entrypoint (/usr/bin/entrypoint.sh) still does all of Rancher's
# start-up; this wrapper decides which identity runs it.
#
# The image user is `rancher` (uid 1001). Run as that user, the wrapper re-executes itself under rootlesskit: a user
# namespace in which `rancher` is uid 0 (its other uids are 100000-165535 from /etc/subuid and /etc/subgid, mapped by
# newuidmap/newgidmap), new mount, PID, UTS, IPC and cgroup namespaces, and a private network namespace reached through
# slirp4netns, with ports 80 and 443 forwarded into it from the container's network namespace. Rancher, its embedded k3s
# (server and agent) and every pod of the local cluster run inside it: root there only; on the host every process of
# this container is uid 1001 or one of its subuids. The container still needs `docker run --privileged`, as upstream's:
# without it Docker's seccomp and AppArmor profiles refuse the namespaces, and the cgroup tree is mounted read-only.
#
# On Ubuntu 24.04 the host's AppArmor restricts user namespaces (kernel.apparmor_restrict_unprivileged_userns=1); Ubuntu's
# stock profile /etc/apparmor.d/rootlesskit lifts it for /usr/bin/rootlesskit, which is why rootlesskit lives at exactly
# that path in this image. Run with `--user 0`, the wrapper hands straight to upstream's entrypoint (upstream's root mode).
set -euo pipefail

# rancher-webhook-guard.sh (both modes): Rancher waits for $HOME/.kube/k3s.yaml after it starts k3s; the guard creates
# it only once a stale rancher.cattle.io webhook configuration can no longer block Rancher's start (upstream #53053).
start_webhook_guard() { rm -f "${HOME:-/home/rancher}/.kube/k3s.yaml"; /usr/bin/rancher-webhook-guard.sh & }

if [ "$(id -u)" = 0 ] && [ -z "${_READYSTACK_USERNS:-}" ]; then
  rm -f /etc/rancher/k3s/config.yaml.d/90-readystack-userns.yaml
  start_webhook_guard
  exec /usr/bin/entrypoint.sh "$@"
fi

if [ -z "${_READYSTACK_USERNS:-}" ]; then
  export _READYSTACK_USERNS=1
  mkdir -p /tmp/rootlesskit
  # The namespaces k3s's own --rootless mode creates (k3s pkg/rootless), wrapped around Rancher as well as k3s. When this
  # container's cgroup is writable (--privileged), rootlesskit moves the container's processes into a child cgroup so the
  # controllers can be delegated to kubelet and pod resource limits are enforced.
  cg="/sys/fs/cgroup$(sed -n 's/^0:://p' /proc/self/cgroup)"
  evac=()
  if [ -w "$cg" ]; then evac=(--evacuate-cgroup2=rancher_evac); fi
  exec /usr/bin/rootlesskit --state-dir=/tmp/rootlesskit/state \
    --net=slirp4netns --mtu=65520 --cidr=10.41.0.0/16 --ifname=tap0 --disable-host-loopback \
    --port-driver=builtin --publish=0.0.0.0:80:80/tcp --publish=0.0.0.0:443:443/tcp \
    --copy-up=/run --propagation=rslave --pidns --cgroupns --utsns --ipcns --reaper=true "${evac[@]}" \
    "$0" "$@"
fi

# Inside the user namespace. Driver jails (jailer.sh) bind-mount /dev nodes, which do not survive a restart: rebuild them.
rm -rf /opt/jail/*
# kubelet in a user namespace: tolerate the sysctls and oom_score_adj the namespace may not set; without a writable
# cgroup tree (never the case under --privileged) also run without per-pod cgroups.
mkdir -p /etc/rancher/k3s/config.yaml.d
{ echo '# Written by /usr/bin/rancher-entrypoint.sh at every start in the rancher user namespace (removed in root mode).'
  echo 'kubelet-arg+:'
  echo '  - feature-gates=KubeletInUserNamespace=true'
  if [ ! -w /sys/fs/cgroup ]; then echo '  - cgroups-per-qos=false'; echo '  - enforce-node-allocatable='; fi
} > /etc/rancher/k3s/config.yaml.d/90-readystack-userns.yaml
start_webhook_guard
exec /usr/bin/entrypoint.sh "$@"
