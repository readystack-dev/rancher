#!/bin/sh
# /usr/local/bin/kubectl of readystack/rancher. The embedded k3s API server listens inside the rootlesskit user and network
# namespace (see /usr/bin/rancher-entrypoint.sh), which `docker exec` does not enter. Run from outside it, this enters the
# namespace (nsenter into rootlesskit's child process) and runs k3s's kubectl there with the k3s admin kubeconfig. Inside
# the namespace, and in root mode (`docker run --user 0`), it is plain k3s kubectl.
if [ "$(id -u)" != 0 ] && [ -z "${_READYSTACK_USERNS:-}" ] && [ -r /tmp/rootlesskit/state/child_pid ]; then
  exec nsenter -t "$(cat /tmp/rootlesskit/state/child_pid)" -U -n -m --preserve-credentials \
    /usr/bin/kubectl --kubeconfig /etc/rancher/k3s/k3s.yaml "$@"
fi
exec /usr/bin/kubectl "$@"
