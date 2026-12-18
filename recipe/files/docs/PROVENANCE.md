# Provenance — Rancher (`v2.16.0-CE-ubuntu24.04-r5`)

Every item below is copied from a record in this archive; the record is named in brackets.

## Source

- Upstream repository: https://github.com/rancher/rancher.git
- Revision built: `v2.16.0` (commit `f8f1c1deec3b62634a6f68255858cfa7dc7f86c2`)
- Source tree: `d05e19743b8f42c660b42de86d85771dd90bcfbfc8e935fc1eee29eadd471fd0` over 3383 files [`docs/provenance/SOURCE_TREE_HASH.json`]
- Community Edition only: enterprise code is removed or refused before the build (CE audit at acquire).

## Build

- Method: `source-rebuild-go`; base image `ubuntu:24.04@sha256:71ce974fca8456629225ce15108a7d8907a5a24da3afc1d45936d043dbf0d8eb`
- Compiled with `--network=none` from vendored source, dependencies and base images; BuildKit pinned to `moby/buildkit:v0.31.2` (shipped in `toolchain/`).
- SOURCE_DATE_EPOCH: `1797530569` [`SOURCE_DATE_EPOCH.txt`]
- Frozen inputs: [`docs/provenance/FREEZE_MANIFEST.json`], build recipe: [`docs/provenance/BUILD_RECIPE.json`].

## Output

- Published image: `readystack/rancher:v2.16.0-CE-ubuntu24.04-r5` — index digest `sha256:b73e966c154ad283d783f9f1fc166f05a5d808ae742803f90069150b8c81f3bd` [`docs/provenance/LOCKED_DIGEST.txt`]
- linux/amd64 image digest `sha256:f34ce7c64b274ce80af832c80fccc796fda27a94959ffd6071a00a5b1901218c` — reproduced from this archive before publishing [`docs/provenance/REPRO_VERIFICATION.json`].

## Attestations and signature

- SBOM + SLSA provenance attached to the image: attached: an SPDX SBOM and SLSA v1 provenance [`docs/provenance/SCOUT_VERDICT.json`]
- cosign signature by the ReadyStack release key: verified before publishing. Check it: `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/rancher:v2.16.0-CE-ubuntu24.04-r5`

## Pinned inputs, and why

- 45 pinned inputs, each with where it came from, why this one, how it was checked and when it was decided: `docs/PINS.md` [`docs/provenance/PINS.json`] (upstream source 2, base and build images 2, image digests 2, language runtimes and toolchains 1, dependency versions readystack sets 13, components from other repositories 11, pins in the kit's dockerfiles 11, readystack's build engine 1, dependencies upstream chose 2).

## Build trail

- How this release passed through the ReadyStack harness, record by record (every chain, drive, stage, review round, defect and check, each naming the record it is copied from): `ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r5.trail.json`, published beside this archive and signed with the release key (`ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r5.trail.json.sigstore`), and readable at https://readystack.dev/products/rancher/trail/v2.16.0-CE-ubuntu24.04-r5.

