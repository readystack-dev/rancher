# Provenance — Rancher (`v2.15.4-CE-ubuntu24.04-r1`)

Every item below is copied from a record in this archive; the record is named in brackets.

## Source

- Upstream repository: https://github.com/rancher/rancher.git
- Revision built: `v2.15.4` (commit `ce34ff101b71dce516e898cabc819d3fad87f4da`)
- Source tree: `1cda2629a270a02665f2420b36b5341f84fef19e33c7b05af1537b2ae7d2dc6a` over 3089 files [`docs/provenance/SOURCE_TREE_HASH.json`]
- Community Edition only: enterprise code is removed or refused before the build (CE audit at acquire).

## Build

- Method: `source-rebuild-go`; base image `ubuntu:24.04@sha256:9c7f200c07e3d4a03e7249d2c16bf66a51120fb876aa2242cf31451412543289`
- Compiled with `--network=none` from vendored source, dependencies and base images; BuildKit pinned to `moby/buildkit:v0.31.2` (shipped in `toolchain/`).
- SOURCE_DATE_EPOCH: `1795906544` [`SOURCE_DATE_EPOCH.txt`]
- Frozen inputs: [`docs/provenance/FREEZE_MANIFEST.json`], build recipe: [`docs/provenance/BUILD_RECIPE.json`].

## Output

- Published image: `readystack/rancher:v2.15.4-CE-ubuntu24.04-r1` — index digest `sha256:c324a883b89915a9a42a8081f33e3ab7dbbbf871645b1c310217aabb0b0eaeee` [`docs/provenance/LOCKED_DIGEST.txt`]
- linux/amd64 image digest `sha256:bb3b14ad7ada033d77d9a4c562ccf58fdcd06320d9981608bc5a17a175a828c9` — reproduced from this archive before publishing [`docs/provenance/REPRO_VERIFICATION.json`].

## Attestations and signature

- SBOM + SLSA provenance attached to the image: attached: an SPDX SBOM and SLSA v1 provenance [`docs/provenance/SCOUT_VERDICT.json`]
- cosign signature by the ReadyStack release key: verified before publishing. Check it: `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/rancher:v2.15.4-CE-ubuntu24.04-r1`

## Pinned inputs, and why

- 47 pinned inputs, each with where it came from, why this one, how it was checked and when it was decided: `docs/PINS.md` [`docs/provenance/PINS.json`] (upstream source 2, base and build images 2, image digests 2, language runtimes and toolchains 1, dependency versions readystack sets 14, components from other repositories 12, pins in the kit's dockerfiles 11, readystack's build engine 1, dependencies upstream chose 2).

## Build trail

- How this release passed through the ReadyStack harness, record by record (every chain, drive, stage, review round, defect and check, each naming the record it is copied from): `ReadyStack-rancher-v2.15.4-CE-ubuntu24.04-r1.trail.json`, published beside this archive and signed with the release key (`ReadyStack-rancher-v2.15.4-CE-ubuntu24.04-r1.trail.json.sigstore`), and readable at https://readystack.dev/products/rancher/trail/v2.15.4-CE-ubuntu24.04-r1.

