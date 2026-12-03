[![ReadyStack](https://readystack.dev/logo.svg)](https://readystack.dev)

**Stable, Open-source Releases, Automated** · [readystack.dev](https://readystack.dev)

[![Docker Hub](https://img.shields.io/badge/Docker%20Hub-readystack%2Francher-2496ED?logo=docker&logoColor=white)](https://hub.docker.com/r/readystack/rancher) [![Docker pulls](https://img.shields.io/docker/pulls/readystack/rancher)](https://hub.docker.com/r/readystack/rancher) [![Grade at release](https://img.shields.io/badge/grade%20at%20release-A%20%2894%25%29-2ea44f)](https://readystack.dev/products/rancher) [![Signed: cosign](https://img.shields.io/badge/signed-cosign-2ea44f)](https://readystack.dev/keys/cosign.pub) ![SBOM: SPDX](https://img.shields.io/badge/SBOM-SPDX-2ea44f) ![Provenance: SLSA v1](https://img.shields.io/badge/provenance-SLSA%20v1-2ea44f) ![Offline rebuild: verified](https://img.shields.io/badge/offline%20rebuild-verified-2ea44f)

# Rancher: ReadyStack build kit

The offline build kit for the Docker image `readystack/rancher:v2.16.0-CE-ubuntu24.04-r2`. It holds what the image is built from (upstream source, base images, toolchain, pinned dependencies) and the documents, so the image can be rebuilt with no network access (`docker build --network=none`).

- Release: [v2.16.0-CE-ubuntu24.04-r2](https://github.com/readystack-dev/rancher/releases/tag/v2.16.0-CE-ubuntu24.04-r2)
- Image: [`docker.io/readystack/rancher:v2.16.0-CE-ubuntu24.04-r2`](https://hub.docker.com/r/readystack/rancher/tags), manifest digest `sha256:d2fd0ad415e68501cd02a1befe10bae9cd4c8e938db84ad13f30e9e7084e3d90`
- Product page: https://readystack.dev/products/rancher
- Source and build recipe: https://readystack.dev/products/rancher/recipe
- Build trail: https://readystack.dev/products/rancher/trail/v2.16.0-CE-ubuntu24.04-r2
- Defects: this repository's Issues (defects recorded from 25 November 2026 on) and https://readystack.dev/defects.html?product=rancher

## The image

SINGLE container, upstream's Docker install: the rancher server process starts an embedded k3s (Kubernetes v1.37.2, server and agent, embedded etcd) and installs its system charts (rancher-webhook, Fleet, system-upgrade-controller, Rancher Turtles, cluster-api) into that local cluster as pods. Unlike upstream's image it runs as the NON-ROOT user rancher (uid 1001): Rancher, k3s and the pods run inside a rootlesskit user namespace (root only inside it; on the host every process is uid 1001 or a subordinate uid 100000-165535), networked through slirp4netns, with ports 80 and 443 forwarded. It still needs docker run --privileged, like upstream's image.

## Who uses Rancher and why

Organisations that deploy containers in production and run Kubernetes clusters in several places.

Rancher is an open-source container management platform. It provisions and manages Kubernetes clusters from one place, with central authentication, access control and monitoring across all of them.

A typical use: A company runs Kubernetes clusters in its own data centre and with a cloud provider. From Rancher, administrators create and upgrade the clusters, apply the same access policies to every team, and see each cluster's health in one view, while developers deploy their applications through its web interface.

From the upstream project's own description: https://github.com/rancher/rancher, https://ranchermanager.docs.rancher.com/getting-started/overview.

## This release

- Docker Scout policy grade at release: **A** (94%), graded 2026-12-03 with `docker scout policy` (CLI 1.26.0, docker-default configuration).
  - Docker Scout counts 129 packages with copyleft licences (GPL, LGPL, MPL), all of them operating-system packages (it counts only packages whose licence it can read; the SBOM lists every component).
- Signed with ReadyStack's release key (fingerprint `04daa92344a52dbc`): https://readystack.dev/keys/cosign.pub.
- Runs as a non-root user (`rancher`).
- Attestations on the image: an SPDX SBOM and SLSA provenance v1.
- Rebuilt from this kit with network egress blocked on 2026-12-03; the rebuilt image digest is the published one.
- Base: Ubuntu 24.04.

The current grade, measured again every day, is on https://readystack.dev/products/rancher.

Rancher is distributed under its upstream licence (Apache-2.0); the kit contains upstream's source under that licence, and each vendored component under its own.

## Download

From the [v2.16.0-CE-ubuntu24.04-r2 release](https://github.com/readystack-dev/rancher/releases/tag/v2.16.0-CE-ubuntu24.04-r2): `ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r2.tar.gz` (678.6 MB), SHA-256 `e8ce8199e22288719619ce3941e70fafd2e6cba214fb4e574f379c8432551079`.

```sh
sha256sum --check --ignore-missing SHA256SUMS
```

## Verify and rebuild

The rebuild statement is signed with the ReadyStack release key. Check the signature before you rely on it:

```sh
cosign verify-blob --key https://readystack.dev/keys/cosign.pub \
  --bundle ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r2.rebuild.json.sigstore ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r2.rebuild.json
```

Unpack with `-p` so file modes are kept, then follow the kit's own README.md and docs/REBUILD.md:

```sh
tar -xpzf ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r2.tar.gz
cd v2.16.0-CE-ubuntu24.04-r2
less README.md docs/REBUILD.md
```

The build trail (`ReadyStack-rancher-v2.16.0-CE-ubuntu24.04-r2.trail.json`, signed the same way, and its Markdown copy) records how this release was built and checked.

## This repository

`recipe/` holds the kit's recipe files (Dockerfiles, build scripts, pins) as published at https://readystack.dev/products/rancher/recipe. The complete kit is the release download. Each release is a tag here. How to report a vulnerability: [SECURITY.md](SECURITY.md).

## About ReadyStack

**Stable, Open-source Releases, Automated.** ReadyStack releases popular open-source apps every week with every available critical and high security fix applied, plus full documentation, reference data, tests and a build recipe that recreates each release bit-for-bit. Each release is rebuilt from its pinned inputs with the network off, checked against its published digest, signed, and scanned and graded again every day. The images and build kits are free, and ReadyStack is soon to be a nonprofit.

[readystack.dev](https://readystack.dev) · [All products](https://readystack.dev/products.html) · [Build kits on GitHub](https://github.com/readystack-dev) · [Defect log](https://readystack.dev/defects.html) · contact@readystack.dev

— ReadyStack · https://readystack.dev
