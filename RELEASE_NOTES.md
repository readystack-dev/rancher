# Rancher v2.16.0 — ReadyStack release `v2.16.0-CE-ubuntu24.04-r9`

Generated 2026-12-29 from this release's build records and strategy. Statements that come from a single record name it in brackets; the others come from this release's strategy and build log.

## Release

- **Image:** `readystack/rancher:v2.16.0-CE-ubuntu24.04-r9` (linux/amd64). Index digest `sha256:515332c943d54da6dca32e76f2cc73872e5f82f9e5919c556b2ee14ebafaffaa` [`docs/provenance/LOCKED_DIGEST.txt`].
- **Image manifest digest:** `sha256:0feb269f785c7cb4b1a7eefc602d5ada88606ce021868e215fc5330f9cbc6d03` [`TARGET_DIGEST.txt`].
- **Upstream:** Rancher v2.16.0 built from source at `v2.16.0` of https://github.com/rancher/rancher — upstream notes: https://github.com/rancher/rancher/releases/tag/v2.16.0 [`docs/provenance/BUILD_RECIPE.json`].
- **Build:** `source-rebuild-go`, compiled offline with `--network=none`.
- **Supersedes:** ReadyStack release `v2.16.0-CE-ubuntu24.04-r8`.

## What changed in this release

- Upstream version unchanged (v2.16.0); ReadyStack rebuild.
- Minimum dependency versions ReadyStack enforces on top of upstream (raised only where upstream's own version was lower); shipped versions from the SBOM [`docs/sbom/SBOM.json`]:
  - `golang.org/x/crypto` at least `v0.56.0`: not raised, upstream already pins `v0.59.0` (shipped: `v0.56.0`)
  - `golang.org/x/net` at least `v0.62.0`: not raised, upstream already pins `v0.62.0` (shipped: `v0.64.0`)
  - `golang.org/x/text` at least `v0.41.0`: not raised, upstream already pins `v0.44.0` (shipped: `v0.44.0`)
  - `golang.org/x/mod` at least `v0.40.0`: not raised, upstream already pins `v0.42.0` (shipped: `v0.42.0`)
  - `google.golang.org/grpc` at least `v1.83.2`: not raised, upstream already pins `v1.85.0` (shipped: `v1.83.2`)
  - `github.com/moby/sys/user` at least `v0.4.1` (shipped: `v0.4.1`)
  - `github.com/pion/dtls/v3` at least `v3.1.13` (shipped: `v3.1.14`)
  - `github.com/pion/stun/v3` at least `v3.1.5` (shipped: `v3.1.5`)
  - `github.com/quic-go/webtransport-go` at least `v0.11.1` (shipped: `v0.11.1`)
  - `github.com/kube-logging/logging-operator` at least `v0.0.0-20260608145523-cf437d7f1e05` (shipped: `v0.0.0-20260608145523-cf437d7f1e05`)
  - `go.opentelemetry.io/otel` at least `v1.47.0`: not raised, upstream already pins `v1.47.0` (shipped: `v1.47.0`)
  - `go.opentelemetry.io/otel/sdk` at least `v1.47.0`: not raised, upstream already pins `v1.47.0` (shipped: `v1.47.0`)
  - `go.opentelemetry.io/otel/trace` at least `v1.47.0`: not raised, upstream already pins `v1.47.0` (shipped: `v1.47.0`)
- Rancher v2.16.0 is unchanged from the release this supersedes (v2.16.0-CE-ubuntu24.04-r8); this release rebuilds it. Changes: curl moves from 8.5.0-2ubuntu10.17 to 8.5.0-2ubuntu10.18 (UBUNTU-CVE-2026-8286); libcurl4t64 moves from 8.5.0-2ubuntu10.17 to 8.5.0-2ubuntu10.18 (UBUNTU-CVE-2026-8286). Settings, ports and data volumes are those of v2.16.0-CE-ubuntu24.04-r8: replace the container with this image on the same volumes.

## Security status at release (measured 2026-12-29)

- **Docker Scout:** 0 fixable critical/high vulnerabilities after 1 OpenVEX statement of ours (`docs/security/VEX.openvex.json`; Docker Scout's default policy does not read them and counts it as fixable); runs as `rancher` (non-root); SBOM + provenance attestations present (SPDX SBOM + SLSA v1) [`docs/provenance/SCOUT_VERDICT.json`].
- **OSV cross-check:** no fixable critical/high vulnerability beyond Docker Scout's findings.
- **Signature:** cosign signature verified by ReadyStack's release gate before publishing; check it yourself with `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/rancher:v2.16.0-CE-ubuntu24.04-r9` (signatures are recorded in the public Sigstore transparency log).
- **ReadyStack release check at release:** passed (ReadyStack's own test, not a Docker Scout grade). Vulnerabilities are disclosed every day and the image never changes, so it is re-checked daily, beside Docker Scout's own dated grade, at https://readystack.dev/queue.

## Reproducibility

Rebuilds offline from this archive to the identical image digest `sha256:0feb269f785c7cb4b1a7eefc602d5ada88606ce021868e215fc5330f9cbc6d03`: run `./BUILD_OFFLINE.sh`, then `./VERIFY_OFFLINE.sh` (add `--online` to confirm the Docker Hub tag holds the same digest). Before publishing, ReadyStack rebuilt the kit with `./BUILD_OFFLINE.sh` and compared the result with the published digest [`docs/provenance/REPRO_VERIFICATION.json`], then ran `./BUILD_OFFLINE.sh` and `./VERIFY_OFFLINE.sh` from this archive (without `--online`).

## Validation

- 17 of 17 use cases passed (17 authored) against the running image [`docs/validation/test-results.json`].

## Known issues

- **low** (ReadyStack package): The bundled system-upgrade-controller never starts on this release: its pod stays in ContainerCreating (`mkdir /etc/pki: permission denied`) [`RSD-rancher-ed439b9db2`] (carried from `v2.15.2-CE-ubuntu24.04-r1`, recorded there as `RSD-rancher-4c17b49a79`)

## Defects fixed

- 6 problems found before release and fixed before it shipped (6 by review); each is listed in `docs/defects/defects.json`.

## Verify this archive

```
sha256sum -c CHECKSUMS.sha256
./BUILD_OFFLINE.sh && ./VERIFY_OFFLINE.sh --online
cosign verify --key https://readystack.dev/keys/cosign.pub readystack/rancher:v2.16.0-CE-ubuntu24.04-r9
```

ReadyStack records every signature in the public Sigstore transparency log (Rekor), so the command needs no extra flags.

