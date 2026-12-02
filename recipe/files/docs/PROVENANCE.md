# Provenance — Rancher (`v2.16.0-CE-ubuntu24.04-r1`)

Every item below is copied from a record in this archive; the record is named in brackets.

## Source

- Upstream repository: https://github.com/rancher/rancher.git
- Revision built: `v2.16.0` (commit `f8f1c1deec3b62634a6f68255858cfa7dc7f86c2`)
- Source tree: `d05e19743b8f42c660b42de86d85771dd90bcfbfc8e935fc1eee29eadd471fd0` over 3383 files [`docs/provenance/SOURCE_TREE_HASH.json`]
- Community Edition only: enterprise code is removed or refused before the build (CE audit at acquire).

## Build

- Method: `source-rebuild-go`; base image `ubuntu:24.04@sha256:9c7f200c07e3d4a03e7249d2c16bf66a51120fb876aa2242cf31451412543289`
- Compiled with `--network=none` from vendored source, dependencies and base images; BuildKit pinned to `moby/buildkit:v0.31.2` (shipped in `toolchain/`).
- SOURCE_DATE_EPOCH: `1796149501` [`SOURCE_DATE_EPOCH.txt`]
- Frozen inputs: [`docs/provenance/FREEZE_MANIFEST.json`], build recipe: [`docs/provenance/BUILD_RECIPE.json`].

## Output

- Published image: `readystack/rancher:v2.16.0-CE-ubuntu24.04-r1` — index digest `sha256:012596ca567d3cc57ac0125bc4d356cab5f3fa502947fc43d81a826447a8200d` [`docs/provenance/LOCKED_DIGEST.txt`]
- linux/amd64 image digest `sha256:3aa109582d9c747d666e549471788d9f8d87c183eb90ff1b2654283989347fdc` — reproduced from this archive before publishing [`docs/provenance/REPRO_VERIFICATION.json`].

## Attestations and signature

- SBOM + SLSA provenance attached to the image: attached: an SPDX SBOM and SLSA v1 provenance [`docs/provenance/SCOUT_VERDICT.json`]
- cosign signature by the ReadyStack release key: verified before publishing. Check it: `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/rancher:v2.16.0-CE-ubuntu24.04-r1`

## Pinned inputs, and why

- 45 pinned inputs, each with where it came from, why this one, how it was checked and when it was decided: `docs/PINS.md` [`docs/provenance/PINS.json`] (upstream source 2, base and build images 2, image digests 2, language runtimes and toolchains 1, dependency versions readystack sets 13, components from other repositories 11, pins in the kit's dockerfiles 11, readystack's build engine 1, dependencies upstream chose 2).

## Build trail

- How this release passed through the ReadyStack harness, record by record (every chain, drive, stage, review round, defect and check, each naming the record it is copied from): `ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r1.trail.json`, published beside this archive and signed with the release key (`ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r1.trail.json.sigstore`), and readable at https://readystack.dev/products/rancher/trail/v2.16.0-CE-ubuntu24.04-r1.

