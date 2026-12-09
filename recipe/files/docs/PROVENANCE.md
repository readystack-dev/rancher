# Provenance — Rancher (`v2.16.0-CE-ubuntu24.04-r3`)

Every item below is copied from a record in this archive; the record is named in brackets.

## Source

- Upstream repository: https://github.com/rancher/rancher.git
- Revision built: `v2.16.0` (commit `f8f1c1deec3b62634a6f68255858cfa7dc7f86c2`)
- Source tree: `d05e19743b8f42c660b42de86d85771dd90bcfbfc8e935fc1eee29eadd471fd0` over 3383 files [`docs/provenance/SOURCE_TREE_HASH.json`]
- Community Edition only: enterprise code is removed or refused before the build (CE audit at acquire).

## Build

- Method: `source-rebuild-go`; base image `ubuntu:24.04@sha256:261d8cb462e9e7dba34577fd5e443220b1d9cc650157958bbab4523a5c5124e2`
- Compiled with `--network=none` from vendored source, dependencies and base images; BuildKit pinned to `moby/buildkit:v0.31.2` (shipped in `toolchain/`).
- SOURCE_DATE_EPOCH: `1796775885` [`SOURCE_DATE_EPOCH.txt`]
- Frozen inputs: [`docs/provenance/FREEZE_MANIFEST.json`], build recipe: [`docs/provenance/BUILD_RECIPE.json`].

## Output

- Published image: `readystack/rancher:v2.16.0-CE-ubuntu24.04-r3` — index digest `sha256:200a1d4a29bd2ce6ca6ad90cbc3870bfb7654032b64a5406de4963e6288ee54e` [`docs/provenance/LOCKED_DIGEST.txt`]
- linux/amd64 image digest `sha256:9f4c7d2c8f4c0108f87046506d835388c04818a7006693f29b111e95ba0b460b` — reproduced from this archive before publishing [`docs/provenance/REPRO_VERIFICATION.json`].

## Attestations and signature

- SBOM + SLSA provenance attached to the image: attached: an SPDX SBOM and SLSA v1 provenance [`docs/provenance/SCOUT_VERDICT.json`]
- cosign signature by the ReadyStack release key: verified before publishing. Check it: `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/rancher:v2.16.0-CE-ubuntu24.04-r3`

## Pinned inputs, and why

- 45 pinned inputs, each with where it came from, why this one, how it was checked and when it was decided: `docs/PINS.md` [`docs/provenance/PINS.json`] (upstream source 2, base and build images 2, image digests 2, language runtimes and toolchains 1, dependency versions readystack sets 13, components from other repositories 11, pins in the kit's dockerfiles 11, readystack's build engine 1, dependencies upstream chose 2).

## Build trail

- How this release passed through the ReadyStack harness, record by record (every chain, drive, stage, review round, defect and check, each naming the record it is copied from): `ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r3.trail.json`, published beside this archive and signed with the release key (`ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r3.trail.json.sigstore`), and readable at https://readystack.dev/products/rancher/trail/v2.16.0-CE-ubuntu24.04-r3.

