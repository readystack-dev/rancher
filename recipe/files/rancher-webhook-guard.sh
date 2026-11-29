#!/bin/bash
# /usr/bin/rancher-webhook-guard.sh — started in the background by rancher-entrypoint.sh at every container start, before
# Rancher. Upstream defect rancher/rancher#53053 (also #45841): after a restart of the single-container install, the
# ValidatingWebhookConfiguration and MutatingWebhookConfiguration "rancher.cattle.io" that rancher-webhook registered
# are still in the datastore, but no rancher-webhook pod is ready yet. Rancher's first namespace creation is then
# refused ("failed calling webhook rancher.cattle.io.namespaces.create-non-kubesystem ... no endpoints available for
# service rancher-webhook"), Rancher exits FATAL, the container restarts and the webhook pod never gets the time to come
# up: a restart loop. Upstream's documented workaround is to delete the configuration by hand.
#
# Rancher (norman pkg/kwrapper/k8s) starts k3s and then waits for $HOME/.kube/k3s.yaml before it does anything else.
# This guard holds that file back: it waits for the k3s API, deletes the two configurations, and only then links
# $HOME/.kube/k3s.yaml to k3s's kubeconfig, so Rancher never starts against an API server that sends its admission calls
# to a webhook that is not running. It deletes them at every start, whatever the rancher-webhook Endpoints say: when the
# API server answers, no pod of this start is running yet, and the EndpointSlice left by the previous run still lists
# the old pod as ready until the endpoint controller catches up (measured on <redacted: internal host>, 2026-10-23: checking it made the guard
# skip the very case it exists for). rancher-webhook re-creates both configurations itself when its pod starts
# (rancher/webhook pkg/server: secretHandler.ensureWebhookConfiguration) and reports ready only after it has, so the
# configurations are absent only while no webhook could answer them. This is upstream's own workaround, automated.
KC=/etc/rancher/k3s/k3s.yaml
LINK="${HOME:-/home/rancher}/.kube/k3s.yaml"
k() { /usr/bin/kubectl --kubeconfig "$KC" --request-timeout=5s "$@"; }
for _ in $(seq 1 600); do
  if [ -s "$KC" ] && k get --raw=/readyz >/dev/null 2>&1; then
    for kind in validatingwebhookconfiguration mutatingwebhookconfiguration; do
      if [ -n "$(k get "$kind" rancher.cattle.io -o name --ignore-not-found 2>/dev/null)" ]; then
        k delete "$kind" rancher.cattle.io --wait=false >/dev/null 2>&1 &&
          echo "rancher-webhook-guard: removed $kind rancher.cattle.io left by the previous run (rancher-webhook registers it again when its pod starts)"
      fi
    done
    break
  fi
  sleep 1
done
mkdir -p "$(dirname "$LINK")"
ln -sfn "$KC" "$LINK"
