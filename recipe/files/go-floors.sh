#!/bin/sh
# go-floors.sh <go module dir> — the CVE floors (strategies/rancher.json dep_bumps), applied raise-only to ONE Go module
# tree, then `go mod tidy && go mod vendor`. Dockerfile.vendor runs it in every Go source stage, so all bundled binaries
# share one list (no per-binary drift).
#
# Raise-only and present-only: a module the tree does not use is skipped, and one it already pins at or above the floor
# is left alone (a bare `go get m@vX` SETS the version, which can DOWNGRADE: traefik chain 475). A module the tree pins
# with a `replace` gets its replace raised (k3s pins x/crypto and x/net that way, and a replace overrides require); a
# replace to a fork keeps the fork's path (containerd/v2 => k3s-io/containerd/v2). Exact versions only, never @latest:
# an unbounded floor resolves differently on every vendor run.
set -eu
cd "$1"
FLOORS='
golang.org/x/crypto v0.56.0
golang.org/x/net v0.64.0
golang.org/x/text v0.41.0
golang.org/x/mod v0.40.0
google.golang.org/grpc v1.83.2
github.com/moby/sys/user v0.4.1
github.com/go-jose/go-jose/v4 v4.1.6
github.com/klauspost/compress v1.20.2
github.com/harvester/harvester v1.8.0
github.com/opencontainers/runc v1.2.8
github.com/nats-io/nats-server/v2 v2.14.3
go.opentelemetry.io/otel v1.47.0
go.opentelemetry.io/otel/sdk v1.47.0
go.opentelemetry.io/otel/trace v1.47.0
github.com/pion/dtls/v3 v3.1.14
github.com/go-openapi/swag/yamlutils v0.27.1
'
# Per-tree floors (FLOORS_EXTRA="module=version ...", set by the stage): modules only one tree links, kept out of the shared list because the
# shared list would also raise them in trees that do not link them (raising cel-go 0.17 -> 0.29 in the containerd fork,
# or logging-operator in the Harvester driver, where MVS then pulled k8s.io/api 0.34 -> 0.36 and broke the build). The Harvester
# stage also raises github.com/harvester/harvester past this list's v1.8.0 to v1.9.0 (see its stage in Dockerfile.vendor).
FLOORS="$FLOORS
$(printf '%s\n' ${FLOORS_EXTRA:-} | tr '=' ' ')"
# Fail closed (L-A133): only "not a known dependency" means the tree does not use the module (an empty answer); any
# other error (a missing go.sum entry, the proxy unreachable) fails floor(), and set -e stops the floors there instead
# of skipping that one and every later one.
ver() {
  e=$(mktemp)
  if v=$(go list -mod=mod -m -f '{{if .Replace}}{{.Replace.Version}}{{else}}{{.Version}}{{end}}' "$1" 2>"$e"); then
    rm -f "$e"; printf '%s\n' "$v"; return 0
  fi
  if grep -q 'not a known dependency' "$e"; then rm -f "$e"; return 0; fi
  cat "$e" >&2; rm -f "$e"; return 1
}
floor() {
  cur=$(ver "$1") || return 1; [ -n "$cur" ] || return 0
  [ "$(printf '%s\n%s\n' "$cur" "$2" | sort -V | tail -1)" = "$cur" ] && return 0
  rp=$(go list -mod=mod -m -f '{{if .Replace}}{{.Replace.Path}}{{end}}' "$1") || return 1
  if [ -n "$rp" ]; then go mod edit -replace="$1=$rp@$2"; else go mod edit -require="$1@$2"; fi
  echo "floor $1 $cur -> $2"
}
# FLOORS_PIN_OTHERS=1 (set by a stage): every module the floors moved through MVS, other than the floored modules and
# golang.org/x / google.golang.org (which the floors themselves need newer), is pinned back to the version the tree
# had, with a replace. The Harvester driver needs it: logging-operator's fixed pseudo-version requires k8s 0.36 and a
# newer controller-runtime, which the driver's kubevirt and controller-runtime code does not compile against; with the
# rest pinned back, only logging-operator's one linked package (pkg/resources/kubetool) moves.
mods() { go list -e -mod=mod -m -f '{{.Path}} {{if .Replace}}{{.Replace.Version}}{{else}}{{.Version}}{{end}}' all 2>/dev/null | sort; }
[ "${FLOORS_PIN_OTHERS:-}" = 1 ] && mods > /tmp/floors-before.txt
echo "$FLOORS" | while read -r m v; do if [ -n "$m" ]; then floor "$m" "$v"; fi; done
go mod tidy
if [ "${FLOORS_PIN_OTHERS:-}" = 1 ]; then
  floored=$(echo "$FLOORS" | awk 'NF {print $1}')
  mods > /tmp/floors-after.txt
  join /tmp/floors-before.txt /tmp/floors-after.txt | awk '$2 != $3 && $2 !~ /^v0\.0\.0$/ {print $1, $2}' |
    while read -r m old; do
      case "$m" in golang.org/x/*|google.golang.org/*) continue ;; esac
      echo "$floored" | grep -qxF "$m" && continue
      go mod edit -replace="$m=$m@$old"; echo "pin $m $old"
    done
  go mod tidy
fi
go mod vendor
