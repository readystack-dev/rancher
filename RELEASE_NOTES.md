# Rancher v2.15.4 — ReadyStack release `v2.15.4-CE-ubuntu24.04-r1`

Generated 2026-11-29 from this release's build records and strategy. Statements that come from a single record name it in brackets; the others come from this release's strategy and build log.

## Release

- **Image:** `readystack/rancher:v2.15.4-CE-ubuntu24.04-r1` (linux/amd64). Index digest `sha256:c324a883b89915a9a42a8081f33e3ab7dbbbf871645b1c310217aabb0b0eaeee` [`docs/provenance/LOCKED_DIGEST.txt`].
- **Image manifest digest:** `sha256:bb3b14ad7ada033d77d9a4c562ccf58fdcd06320d9981608bc5a17a175a828c9` [`TARGET_DIGEST.txt`].
- **Upstream:** Rancher v2.15.4 built from source at `v2.15.4` of https://github.com/rancher/rancher — upstream notes: https://github.com/rancher/rancher/releases/tag/v2.15.4 [`docs/provenance/BUILD_RECIPE.json`].
- **Build:** `source-rebuild-go`, compiled offline with `--network=none`.
- **Supersedes:** ReadyStack release `v2.15.3-CE-ubuntu24.04-r5`.

## What changed in this release

- Upstream version v2.15.3 → v2.15.4.
- Minimum dependency versions ReadyStack enforces on top of upstream (raised only where upstream's own version was lower); shipped versions from the SBOM [`docs/sbom/SBOM.json`]:
  - `golang.org/x/crypto` at least `v0.56.0`: not raised, upstream already pins `v0.59.0` (shipped: `v0.56.0`)
  - `golang.org/x/net` at least `v0.62.0`: not raised, upstream already pins `v0.62.0` (shipped: `v0.62.0`)
  - `golang.org/x/text` at least `v0.41.0`: not raised, upstream already pins `v0.44.0` (shipped: `v0.43.0`)
  - `golang.org/x/mod` at least `v0.40.0`: not raised, upstream already pins `v0.42.0` (shipped: `v0.41.0`)
  - `google.golang.org/grpc` at least `v1.83.2`: not raised, upstream already pins `v1.83.2` (shipped: `v1.83.2`)
  - `github.com/moby/sys/user` at least `v0.4.1` (shipped: `v0.4.1`)
  - `github.com/google/cel-go` at least `v0.29.0`: not raised, upstream already pins `v0.30.0` (shipped: `v0.29.0`)
  - `github.com/pion/dtls/v3` at least `v3.1.4` (shipped: `v3.1.4`)
  - `github.com/pion/stun/v3` at least `v3.1.5` (shipped: `v3.1.5`)
  - `github.com/quic-go/webtransport-go` at least `v0.11.1` (shipped: `v0.11.1`)
  - `github.com/kube-logging/logging-operator` at least `v0.0.0-20260608145523-cf437d7f1e05` (shipped: `v0.0.0-20260608145523-cf437d7f1e05`)
  - `go.opentelemetry.io/otel` at least `v1.47.0`: not raised, upstream already pins `v1.47.0` (shipped: `v1.47.0`)
  - `go.opentelemetry.io/otel/sdk` at least `v1.47.0`: not raised, upstream already pins `v1.47.0` (shipped: `v1.47.0`)
  - `go.opentelemetry.io/otel/trace` at least `v1.47.0`: not raised, upstream already pins `v1.47.0` (shipped: `v1.47.0`)
- This release moves Rancher from 2.15.3 to 2.15.4, a newer release of upstream's 2.15.x line, built from the public v2.15.4 source (Apache-2.0). Upstream's GitHub release for it carries no release notes (https://github.com/rancher/rancher/releases/tag/v2.15.4) and upstream published no Docker Hub image of it. It supersedes v2.15.3-CE-ubuntu24.04-r5. With it move the components upstream's v2.15.4 packaging names, each built from source at its tag: k3s v1.36.6+k3s1 (Kubernetes v1.36.6, with k3s's containerd fork v2.3.7-k3s1.36), rancher-machine v0.15.0-rancher145.4, rancher-system-agent v0.15.4 and the wins agent v0.15.4; the dashboard UI bundle v2.15.4; and the chart versions Rancher installs (Fleet 110.0.4+up0.16.4, the webhook 110.0.5+up0.11.5, remotedialer-proxy 110.0.4+up0.8.4), which the chart repositories bundled in the image now hold. The Harvester machine driver moves to its newest release v1.1.2, and runc to v1.4.4, which fixes CVE-2026-119101 (high). Downstream clusters' agent image (CATTLE_AGENT_IMAGE) is registry.rancher.com/rancher/rancher-agent:v2.15.4: upstream published v2.15.4's agent image on SUSE's registry.rancher.com, which serves it without a login, and not on Docker Hub. It also raises go.opentelemetry.io/otel, otel/sdk and otel/trace to v1.47.0 (GO-2026-6975, GHSA-q7gw-24fr-5p69, medium). Settings, ports and data volumes are those of v2.15.3-CE-ubuntu24.04-r5: replace the container with this image on the same volumes.

## Security status at release (measured 2026-11-29)

- **Docker Scout:** 0 fixable critical/high vulnerabilities after 1 OpenVEX statement of ours (`docs/security/VEX.openvex.json`; Docker Scout's default policy does not read them and counts it as fixable); runs as `rancher` (non-root); SBOM + provenance attestations present (SPDX SBOM + SLSA v1) [`docs/provenance/SCOUT_VERDICT.json`].
- **OSV cross-check:** no fixable critical/high vulnerability beyond Docker Scout's findings.
- **Signature:** cosign signature verified by ReadyStack's release gate before publishing; check it yourself with `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/rancher:v2.15.4-CE-ubuntu24.04-r1` (signatures are recorded in the public Sigstore transparency log).
- **ReadyStack release check at release:** passed (ReadyStack's own test, not a Docker Scout grade). Vulnerabilities are disclosed every day and the image never changes, so it is re-checked daily, beside Docker Scout's own dated grade, at https://readystack.dev/queue.

## Reproducibility

Rebuilds offline from this archive to the identical image digest `sha256:bb3b14ad7ada033d77d9a4c562ccf58fdcd06320d9981608bc5a17a175a828c9`: run `./BUILD_OFFLINE.sh`, then `./VERIFY_OFFLINE.sh` (add `--online` to confirm the Docker Hub tag holds the same digest). Before publishing, ReadyStack rebuilt the kit with `./BUILD_OFFLINE.sh` and compared the result with the published digest [`docs/provenance/REPRO_VERIFICATION.json`], then ran `./BUILD_OFFLINE.sh` and `./VERIFY_OFFLINE.sh` from this archive (without `--online`).

## Validation

- 13 of 13 use cases passed (13 authored) against the running image [`docs/validation/test-results.json`].

## Known issues

- **medium** (ReadyStack package): CVE-2026-123158 in openssh-client 1:9.6p1-3ubuntu13.20 is on CISA's Known Exploited Vulnerabilities list — CVE-2026-123158 (https://alpinelinux.org/posts/2026-11-05-openssh-password-authentication-bypass/) [`RSD-rancher-163f1f09d9`] (carried from `v2.15.3-CE-ubuntu24.04-r1`, recorded there as `RSD-rancher-a63e03cc38`)
- **low** (ReadyStack package): The bundled system-upgrade-controller never starts on this release: its pod stays in ContainerCreating (`mkdir /etc/pki: permission denied`) [`RSD-rancher-d737185d80`] (carried from `v2.15.2-CE-ubuntu24.04-r1`, recorded there as `RSD-rancher-4c17b49a79`)

## Defects fixed

- 29 problems found before release and fixed before it shipped (29 by review); each is listed in `docs/defects/defects.json`.

## Verify this archive

```
sha256sum -c CHECKSUMS.sha256
./BUILD_OFFLINE.sh && ./VERIFY_OFFLINE.sh --online
cosign verify --key https://readystack.dev/keys/cosign.pub readystack/rancher:v2.15.4-CE-ubuntu24.04-r1
```

ReadyStack records every signature in the public Sigstore transparency log (Rekor), so the command needs no extra flags.

