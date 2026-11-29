# =====================================================================
# Rancher v2.15.4 L-009 HERMETIC OFFLINE BUILD — the canonical, attestation-producing build. build_kit runs
#   docker buildx build --builder readystack-builder-max --network=none
#     --attest type=provenance,mode=max --attest type=sbom --push <git-context>
# Pinned-public-base + vendored model: golang 1.26.11 + ubuntu 24.04 pinned BY DIGEST (BASE_IMAGE_DIGESTS.lock);
# vendored/*-src are fully vendored Go trees (GOPROXY=off, -mod=vendor), every Go program in the image compiled here
# on the one pinned Go; vendored/assets holds the checksummed non-Go inputs; vendored/debs is the apt closure.
# Dockerfile and Dockerfile.offline are byte copies of this file (the repo-wide convention).
#
# SHAPE: upstream's single-container Rancher ("docker run --privileged"): the rancher server starts an embedded k3s
# (server + agent, so containerd, runc and the CNI plugins run inside this container) and installs its system charts
# into it. Same file layout, entrypoint and environment as upstream's package/Dockerfile `server` target, on Ubuntu,
# but NON-ROOT: the image user is `rancher` (uid 1001) and rancher-entrypoint.sh runs upstream's entrypoint, Rancher and
# k3s inside a rootlesskit user namespace (rancher-entrypoint.sh explains; --user 0 gives upstream's root mode).
# =====================================================================
FROM golang:1.26.11-bookworm@sha256:dc40a13b61304647ed7e5d581d246b86413dfc29d63c6d018310feb93cd98fc0 AS gobuild
# libseccomp-dev for runc and k3s (both built with seccomp support, as upstream builds them), dpkg'd offline.
RUN --mount=type=bind,source=vendored/builddebs,target=/tmp/builddebs dpkg -i /tmp/builddebs/*.deb
ENV GOTOOLCHAIN=local GOWORK=off GOFLAGS="-mod=vendor -buildvcs=false" GOPROXY=off CGO_ENABLED=0
# Fail closed on a stale toolchain: `go version <binary>` reads the toolchain recorded in the binary. gocheck ends every
# compile RUN, and it also empties the Go build cache, so no stage's layer keeps its cache: with it, the twelve compile
# stages' layers held well over 100 GB on the build host (<redacted: internal host> ran out of disk at build_kit, chain 618).
RUN printf '%s\n' '#!/bin/sh' 'set -eu' 'for b in "$@"; do v=$(go version "$b" | awk "{print \$2}"); echo "$b: $v";' \
      '[ "$(printf "%s\n%s\n" go1.26.11 "$v" | sort -V | head -n1)" = go1.26.11 ] || { echo "$b built with $v < go1.26.11" >&2; exit 1; }; done' \
      'go clean -cache' > /usr/local/bin/gocheck && chmod 0755 /usr/local/bin/gocheck

# rancher server: upstream's server-build stage (TAGS=k8s, -X version.Version / version.GitCommit, static).
FROM gobuild AS rancher-build
WORKDIR /src
COPY vendored/rancher-src/ .
RUN go build -trimpath -tags k8s -ldflags "-s -w \
      -X github.com/rancher/rancher/pkg/version.Version=v2.15.4 \
      -X github.com/rancher/rancher/pkg/version.GitCommit=ce34ff1" -o /out/rancher . && \
    gocheck /out/rancher && /out/rancher --version | grep -q 'v2\.15\.4'

# k3s v1.36.6+k3s1 ./cmd/server: upstream scripts/build's k3s step (same tags, version stamps; CGO for kine's sqlite
# and seccomp). buildDate is the k3s tag commit's committer date, not the wall clock. Not static (upstream links
# statically against musl in its dapper image): glibc and libseccomp come from the Ubuntu runtime.
FROM gobuild AS k3s-build
WORKDIR /k3s
COPY vendored/k3s-src/ .
ENV CGO_ENABLED=1
RUN CGO_CFLAGS="-DSQLITE_ENABLE_DBSTAT_VTAB=1 -DSQLITE_USE_ALLOCA=1" go build -trimpath \
      -tags "ctrd netcgo osusergo providerless urfave_cli_no_docs sqlite_omit_load_extension apparmor seccomp no_cri_dockerd" \
      -ldflags "-s -w \
      -X github.com/k3s-io/k3s/pkg/version.Version=v1.36.6+k3s1 \
      -X github.com/k3s-io/k3s/pkg/version.GitCommit=fa45d6a5 \
      -X k8s.io/client-go/pkg/version.gitVersion=v1.36.6+k3s1 \
      -X k8s.io/client-go/pkg/version.gitCommit=fa45d6a5ad0c9b8fdf90cf6a2eeeafaccfb60709 \
      -X k8s.io/client-go/pkg/version.gitTreeState=clean \
      -X k8s.io/client-go/pkg/version.buildDate=2026-10-29T22:49:32Z \
      -X k8s.io/component-base/version.gitVersion=v1.36.6+k3s1 \
      -X k8s.io/component-base/version.gitCommit=fa45d6a5ad0c9b8fdf90cf6a2eeeafaccfb60709 \
      -X k8s.io/component-base/version.gitTreeState=clean \
      -X k8s.io/component-base/version.buildDate=2026-10-29T22:49:32Z \
      -X sigs.k8s.io/cri-tools/pkg/version.Version=v1.36.0-k3s1 \
      -X github.com/containerd/containerd/v2/version.Version=v2.3.7-k3s1.36 \
      -X github.com/containerd/containerd/v2/version.Package=github.com/k3s-io/containerd/v2 \
      -X github.com/cloudnativelabs/kube-router/v2/pkg/version.Version=v2.11.1-k3s1 \
      -X github.com/cloudnativelabs/kube-router/v2/pkg/version.BuildDate=2026-10-29T22:49:32Z \
      -X github.com/Mirantis/cri-dockerd/cmd/version.Version=v0.3.19-k3s5 \
      -X github.com/Mirantis/cri-dockerd/cmd/version.GitCommit=HEAD \
      -X github.com/Mirantis/cri-dockerd/cmd/version.BuildTime=2026-10-29T22:49:32Z \
      -X go.etcd.io/etcd/api/v3/version.GitSHA=HEAD \
      -X github.com/k3s-io/helm-controller/pkg/controllers/chart.DefaultJobImage=rancher/klipper-helm:v0.13.3-build20261021" \
      -o /out/k3s ./cmd/server && \
    gocheck /out/k3s && /out/k3s --version | grep -q 'k3s version v1\.36\.6+k3s1 (fa45d6a5)'

# containerd-shim-runc-v2 from k3s's containerd fork (scripts/build: TAGS with netcgo -> netgo, CGO).
FROM gobuild AS shim-build
WORKDIR /ctrd
COPY vendored/containerd-src/ .
ENV CGO_ENABLED=1
RUN go build -trimpath -tags "ctrd netgo osusergo providerless urfave_cli_no_docs apparmor seccomp" -ldflags "-s -w \
      -X github.com/containerd/containerd/v2/version.Version=v2.3.7-k3s1.36 \
      -X github.com/containerd/containerd/v2/version.Package=github.com/k3s-io/containerd/v2" \
      -o /out/containerd-shim-runc-v2 ./cmd/containerd-shim-runc-v2 && gocheck /out/containerd-shim-runc-v2

# runc v1.4.4 (CVE-2026-119101, high; k3s v1.36.6+k3s1 pins v1.4.2): upstream's Makefile `runc` target (PIE, BUILDTAGS
# "seccomp urfave_cli_no_docs", -X main.gitCommit).
FROM gobuild AS runc-build
WORKDIR /runc
COPY vendored/runc-src/ .
ENV CGO_ENABLED=1
RUN go build -trimpath -buildmode=pie -tags "seccomp urfave_cli_no_docs" \
      -ldflags "-s -w -X main.gitCommit=v1.4.4-0-g6d1032f" -o /out/runc . && \
    gocheck /out/runc && /out/runc --version | grep -q 'runc version 1\.4\.4'

# CNI multicall (bandwidth bridge firewall flannel host-local loopback portmap), k3s scripts/build's flags.
FROM gobuild AS cni-build
WORKDIR /cni
COPY vendored/cni-src/ .
RUN go build -trimpath -tags "ctrd netcgo osusergo providerless urfave_cli_no_docs" -ldflags "-s -w \
      -X github.com/containernetworking/plugins/pkg/utils/buildversion.BuildVersion=v1.9.1-k3s1 \
      -X github.com/containernetworking/plugins/plugins/meta/flannel.Program=flannel \
      -X github.com/containernetworking/plugins/plugins/meta/flannel.Version=v1.9.0-flannel1+v0.28.10 \
      -X github.com/containernetworking/plugins/plugins/meta/flannel.Commit=HEAD \
      -X github.com/containernetworking/plugins/plugins/meta/flannel.buildDate=2026-10-29T22:49:32Z" \
      -o /out/cni . && gocheck /out/cni

FROM gobuild AS etcdctl-build
WORKDIR /etcd/etcdctl
COPY vendored/etcd-src/ /etcd/
RUN go build -trimpath -ldflags "-s -w -X go.etcd.io/etcd/api/v3/version.GitSHA=a334642" -o /out/etcdctl . && \
    gocheck /out/etcdctl && /out/etcdctl version | grep -q 'etcdctl version: 3\.6\.15'

FROM gobuild AS machine-build
WORKDIR /machine
COPY vendored/machine-src/ .
RUN go build -trimpath -tags netgo -ldflags "-s -w \
      -X github.com/rancher/machine/version.Version=v0.15.0-rancher145.4 \
      -X github.com/rancher/machine/version.GitCommit=f0f90e1" -o /out/rancher-machine ./cmd/rancher-machine && \
    gocheck /out/rancher-machine && /out/rancher-machine --version | grep -q 'v0\.15\.0-rancher145\.4'

FROM gobuild AS drivers-build
COPY vendored/linode-src/ /linode/
COPY vendored/harvester-src/ /harvester/
RUN cd /linode && go build -trimpath -ldflags "-s -w \
      -X github.com/linode/docker-machine-driver-linode/pkg/drivers/linode.VERSION=v0.1.16" \
      -o /out/docker-machine-driver-linode . && \
    cd /harvester && go build -trimpath -ldflags "-s -w -X main.VERSION=v1.1.2" -o /out/docker-machine-driver-harvester . && \
    gocheck /out/docker-machine-driver-linode /out/docker-machine-driver-harvester

# The agent downloads Rancher serves from /assets to the nodes of the clusters it manages: rancher-system-agent for
# linux amd64 and arm64, and the Windows wins agent and csi-proxy. Cross-compiled (CGO off) from source.
FROM gobuild AS agents-build
COPY vendored/sysagent-src/ /sysagent/
COPY vendored/wins-src/ /wins/
COPY vendored/csiproxy-src/ /csiproxy/
ARG SOURCE_DATE_EPOCH=1795906544
RUN cd /sysagent && for a in amd64 arm64; do GOARCH=$a go build -trimpath -ldflags "-s -w \
      -X github.com/rancher/system-agent/pkg/version.Version=v0.15.4 \
      -X github.com/rancher/system-agent/pkg/version.GitCommit=b48341e" -o /out/rancher-system-agent-$a . ; done && \
    cd /wins && GOOS=windows GOARCH=amd64 go build -trimpath -ldflags "-s -w \
      -X github.com/rancher/wins/pkg/defaults.AppVersion=v0.15.4 \
      -X github.com/rancher/wins/pkg/defaults.AppCommit=5fde881" -o /out/wins.exe ./cmd/ && \
    cd /csiproxy && GOOS=windows GOARCH=amd64 go build -trimpath -ldflags "-s -w" -o /tmp/csi/bin/csi-proxy.exe ./cmd/csi-proxy && \
    : "${SOURCE_DATE_EPOCH:?SOURCE_DATE_EPOCH must be set for a reproducible build}" && \
    tar --sort=name --mtime=@"$SOURCE_DATE_EPOCH" --owner=0 --group=0 --numeric-owner -C /tmp/csi -cf - bin \
      | gzip -n -9 > /out/csi-proxy-v1.1.3.tar.gz && \
    gocheck /out/rancher-system-agent-amd64 /out/rancher-system-agent-arm64 /out/wins.exe /tmp/csi/bin/csi-proxy.exe

# rootlesskit v3.3.0 (the user namespace + slirp4netns network + port forwarding Rancher and k3s run in), CGO off.
FROM gobuild AS rootlesskit-build
WORKDIR /rlk
COPY vendored/rootlesskit-src/ .
RUN go build -trimpath -ldflags "-s -w" -o /out/rootlesskit ./cmd/rootlesskit && \
    gocheck /out/rootlesskit && /out/rootlesskit --version | grep -q 'rootlesskit version 3\.3\.0'

FROM ubuntu:24.04@sha256:9c7f200c07e3d4a03e7249d2c16bf66a51120fb876aa2242cf31451412543289
ENV DEBIAN_FRONTEND=noninteractive
# Offline apt: dpkg-install the vendored closure (CVE upgrades + runtime packages) with no network; --skip-same-version
# passes for Pre-Depends chains, then fail closed unless every vendored deb is ii at its vendored version (L-A106). The
# removed paths are wall-clock or host-derived (dpkg/apt logs, the ldconfig aux-cache).
# vendored/debs: bind-mounted (read-only), so never a layer of the image (kit migration vendored-bind-mount)
RUN --mount=type=bind,source=vendored/debs,target=/tmp/debs \
    set --; for f in /tmp/debs/*.deb; do [ -e "$f" ] && set -- "$@" "$f"; done; \
    for pass in 1 2 3 4 5; do [ $# -eq 0 ] || dpkg -i --skip-same-version "$@" >/dev/null 2>&1 && break; done; \
    dpkg --configure -a && bad= && for d in "$@"; do p=$(dpkg-deb -f "$d" Package) v=$(dpkg-deb -f "$d" Version); \
      case "$(dpkg-query -W -f='${Version} ${db:Status-Abbrev}' "$p" 2>/dev/null)" in "$v ii"*) ;; *) bad="$bad $p=$v" ;; esac; done && \
    { [ -z "$bad" ] || { echo "vendored debs not installed at their vendored version:$bad" >&2; false; }; } && \
    rm -rf /var/lib/apt/lists/* \
           /var/log/dpkg.log /var/log/alternatives.log /var/log/apt \
           /var/cache/ldconfig/aux-cache /var/cache/fontconfig
# Reproducibility: /etc/shadow field 3 is days-since-epoch AT BUILD TIME, so without the freeze the digest changes
# with the calendar. ARG, never ENV: an ENV would persist into the image config and change the digest.
ARG SOURCE_DATE_EPOCH=1795906544
# upstream's `base` stage: the rancher user + jail-accessors group, the state and jail directories, kubeconfig links.
# /var/lib/ca-certificates/ca-bundle.pem is SUSE's CA bundle path, which upstream's jailer.sh copies into each driver
# jail; on Ubuntu it links to the system bundle so the unmodified script works.
# Non-root: the subordinate ids of the rancher user namespace, its home with the kubeconfig links norman's embedded mode
# reads ($HOME/.kube/k3s.yaml, linked at each start by rancher-webhook-guard.sh; k3s, as uid 0 inside the namespace,
# writes /etc/rancher/k3s/k3s.yaml), and every path
# Rancher, k3s and the entrypoints write owned by rancher (uid 1001 = uid 0 inside the namespace).
RUN useradd -u 1001 -m rancher && groupadd jail-accessors && usermod -aG jail-accessors rancher && \
    echo 'rancher:100000:65536' > /etc/subuid && echo 'rancher:100000:65536' > /etc/subgid && \
    mkdir -p /var/lib/rancher /var/lib/cattle /opt/jail /opt/drivers/management-state/bin && \
    mkdir -p /etc/rancher/k3s /home/rancher/.kube /var/lib/kubelet /var/lib/cni /var/log/auditlog && \
    ln -s /etc/rancher/k3s/k3s.yaml /home/rancher/.kube/config && \
    chgrp jail-accessors /var/lib/rancher /var/lib/cattle /usr/local/bin && \
    chmod 750            /var/lib/rancher /var/lib/cattle /usr/local/bin && \
    chmod g+s            /var/lib/rancher /var/lib/cattle /usr/local/bin && \
    mkdir /root/.kube && ln -s /etc/rancher/k3s/k3s.yaml /root/.kube/k3s.yaml && \
    ln -s /etc/rancher/k3s/k3s.yaml /root/.kube/config && \
    mkdir -p /var/lib/ca-certificates && ln -s /etc/ssl/certs/ca-certificates.crt /var/lib/ca-certificates/ca-bundle.pem && \
    chown -R rancher:rancher /etc/rancher /home/rancher /var/lib/rancher /var/lib/cattle /var/lib/kubelet /var/lib/cni \
      /var/log /opt/jail /opt/drivers /etc/ssl/certs && \
    : "${SOURCE_DATE_EPOCH:?SOURCE_DATE_EPOCH must be set for a reproducible build}" && \
    sed -ri "s/^([^:]*:[^:]*):[0-9]*:/\\1:$((SOURCE_DATE_EPOCH/86400)):/" /etc/shadow && \
    rm -f /etc/passwd- /etc/shadow- /etc/group- /etc/gshadow-
COPY --from=rancher-build /out/rancher /usr/bin/rancher
COPY --from=k3s-build /out/k3s /usr/bin/k3s
COPY --from=shim-build /out/containerd-shim-runc-v2 /usr/bin/containerd-shim-runc-v2
COPY --from=runc-build /out/runc /usr/bin/runc
COPY --from=cni-build /out/cni /usr/bin/cni
COPY --from=etcdctl-build /out/etcdctl /usr/bin/etcdctl
COPY --from=machine-build /out/rancher-machine /usr/bin/rancher-machine
COPY --chown=rancher:rancher --from=drivers-build /out/ /opt/drivers/management-state/bin/
COPY --chown=rancher:rancher --from=agents-build /out/ /usr/share/rancher/ui-dashboard/assets/
COPY --chown=rancher:rancher vendored/assets/system-agent-install.sh vendored/assets/system-agent-uninstall.sh \
     vendored/assets/wins-agent-install.ps1 vendored/assets/wins-agent-uninstall.ps1 /usr/share/rancher/ui-dashboard/assets/
COPY --chmod=0644 vendored/assets/kdm-data.json /var/lib/rancher-data/driver-metadata/data.json
COPY --chown=root:root --chmod=0755 vendored/rancher-src/package/loglevel vendored/rancher-src/package/entrypoint.sh /usr/bin/
COPY --from=rootlesskit-build /out/rootlesskit /usr/bin/rootlesskit
# jailer.sh is upstream's with the two user-namespace fallbacks marked in it; kubectl-userns.sh enters the namespace for
# `docker exec <container> kubectl ...`.
COPY --chown=root:root --chmod=0755 jailer.sh rancher-entrypoint.sh rancher-webhook-guard.sh /usr/bin/
COPY --chown=root:root --chmod=0755 kubectl-userns.sh /usr/local/bin/kubectl
# The links upstream makes (k3s multicall + CNI multicall, reset-password/ensure-default-admin, driver links in the
# asset directory), the two UI bundles unpacked where upstream unpacks them, and the bundled chart repositories.
# upstream's entrypoint.sh moves the container's processes into /init and enables the cgroup-v2 controllers; that step
# now runs only when the cgroup tree is writable by the entrypoint's user (it is under --privileged, inside the user
# namespace too, once rootlesskit has evacuated the container's cgroup).
RUN sed -i 's|\[ -f /sys/fs/cgroup/cgroup.controllers \]; then|[ -f /sys/fs/cgroup/cgroup.controllers ] \&\& [ -w /sys/fs/cgroup ]; then|' \
      /usr/bin/entrypoint.sh && grep -q '\[ -w /sys/fs/cgroup \]' /usr/bin/entrypoint.sh && \
    cd /usr/bin && \
    for l in containerd crictl ctr k3s-agent k3s-etcd-snapshot k3s-server kubectl; do ln -s k3s "$l"; done && \
    for l in bandwidth bridge firewall flannel host-local loopback portmap; do ln -s cni "$l"; done && \
    ln -s rancher reset-password && ln -s rancher ensure-default-admin && \
    ln -s /opt/drivers/management-state/bin/docker-machine-driver-linode /usr/share/rancher/ui-dashboard/assets/ && \
    ln -s /opt/drivers/management-state/bin/docker-machine-driver-harvester /usr/share/rancher/ui-dashboard/assets/ && \
    mkdir -p /usr/share/rancher/ui-dashboard/api-ui /usr/share/rancher/ui-dashboard/dashboard
# The UI bundles and chart tars are bind-mounted (read-only), so only their unpacked contents become image layers.
RUN --mount=type=bind,source=vendored/assets,target=/tmp/assets \
    tar -xzf /tmp/assets/api-ui-1.1.11.tar.gz -C /usr/share/rancher/ui-dashboard/api-ui --strip-components=1 --no-same-owner && \
    tar -xzf /tmp/assets/dashboard-v2.15.4.tar.gz -C /usr/share/rancher/ui-dashboard/dashboard --strip-components=2 --no-same-owner && \
    cd /usr/share/rancher/ui-dashboard && \
    ln -s dashboard/index.html index.html && ln -s dashboard/robots.txt robots.txt && \
    ln -s dashboard/humans.txt humans.txt && ln -s dashboard/VERSION.txt VERSION.txt && \
    mkdir -p /var/lib/rancher-data/local-catalogs/v2 && \
    for t in /tmp/assets/catalog-*.tar; do tar -xf "$t" -C /var/lib/rancher-data/local-catalogs/v2 --no-same-owner; done && \
    mkdir -p /var/lib/rancher/k3s/agent/images && \
    chown -R rancher:rancher /usr/share/rancher /var/lib/rancher-data /var/lib/rancher
WORKDIR /var/lib/rancher
ENV CATTLE_CHART_DEFAULT_BRANCH=release-v2.15 \
    CATTLE_PARTNER_CHART_DEFAULT_BRANCH=main \
    CATTLE_RKE2_CHART_DEFAULT_BRANCH=main \
    CATTLE_MACHINE_VERSION=v0.15.0-rancher145.4 \
    CATTLE_K3S_VERSION=v1.36.6+k3s1 \
    CATTLE_MACHINE_PROVISION_IMAGE=rancher/machine:v0.15.0-rancher145.4 \
    CATTLE_ETCD_VERSION=v3.6.15 \
    DOCKER_MACHINE_LINODE_VERSION=v0.1.16 \
    CATTLE_HELM_VERSION=v4.2.4 \
    DOCKER_MACHINE_HARVESTER_VERSION=v1.1.2 \
    CATTLE_KDM_BRANCH=release-v2.15 \
    CATTLE_WINS_AGENT_VERSION=v0.15.4 \
    CATTLE_WINS_AGENT_INSTALL_SCRIPT=https://raw.githubusercontent.com/rancher/wins/v0.15.4/install.ps1 \
    CATTLE_WINS_AGENT_UNINSTALL_SCRIPT=https://raw.githubusercontent.com/rancher/wins/v0.15.4/uninstall.ps1 \
    CATTLE_WINS_AGENT_UPGRADE_IMAGE=rancher/wins:v0.15.4 \
    CATTLE_CSI_PROXY_AGENT_VERSION=v1.1.3 \
    CATTLE_SYSTEM_AGENT_VERSION=v0.15.4 \
    CATTLE_SYSTEM_AGENT_DOWNLOAD_PREFIX=https://github.com/rancher/system-agent/releases/download \
    CATTLE_SYSTEM_AGENT_UPGRADE_IMAGE=rancher/system-agent:v0.15.4-suc \
    CATTLE_SYSTEM_AGENT_INSTALLER_IMAGE=rancher/system-agent-installer- \
    CATTLE_SYSTEM_AGENT_INSTALL_SCRIPT=https://github.com/rancher/system-agent/releases/download/v0.15.4/install.sh \
    CATTLE_SYSTEM_AGENT_UNINSTALL_SCRIPT=https://github.com/rancher/system-agent/releases/download/v0.15.4/system-agent-uninstall.sh \
    CATTLE_SYSTEM_UPGRADE_CONTROLLER_CHART_VERSION=110.0.0 \
    CATTLE_AKS_OPERATOR_VERSION= \
    CATTLE_EKS_OPERATOR_VERSION= \
    CATTLE_GKE_OPERATOR_VERSION= \
    CATTLE_ALI_OPERATOR_VERSION= \
    CATTLE_FLEET_MIN_VERSION= \
    CATTLE_FLEET_VERSION=110.0.4+up0.16.4 \
    CATTLE_RANCHER_WEBHOOK_VERSION=110.0.5+up0.11.5 \
    CATTLE_REMOTEDIALER_PROXY_VERSION=110.0.4+up0.8.4 \
    CATTLE_RANCHER_TURTLES_VERSION=110.0.4+up0.27.4 \
    CATTLE_CSP_ADAPTER_MIN_VERSION=110.0.1+up10.0.1 \
    CATTLE_DASHBOARD_UI_VERSION=v2.15.4 \
    CATTLE_CLI_VERSION=v2.15.4 \
    CATTLE_BASE_UI_BRAND= \
    CATTLE_BASE_RKE2_PROVISIONING_PRIME_DEFAULT= \
    CATTLE_BASE_CLUSTER_AUTOSCALER_CHART_REPOSITORY= \
    CATTLE_BASE_CLUSTER_AUTOSCALER_IMAGE= \
    CATTLE_API_UI_VERSION=1.1.11 \
    AUDIT_LOG_PATH=/var/log/auditlog/rancher-api-audit.log \
    AUDIT_LOG_MAXAGE=10 \
    AUDIT_LOG_MAXBACKUP=10 \
    AUDIT_LOG_MAXSIZE=100 \
    AUDIT_LEVEL=0 \
    CATTLE_CLI_URL_DARWIN=https://releases.rancher.com/cli2/v2.15.4/rancher-darwin-amd64-v2.15.4.tar.gz \
    CATTLE_CLI_URL_LINUX=https://releases.rancher.com/cli2/v2.15.4/rancher-linux-amd64-v2.15.4.tar.gz \
    CATTLE_CLI_URL_WINDOWS=https://releases.rancher.com/cli2/v2.15.4/rancher-windows-386-v2.15.4.zip \
    ETCDCTL_API=3 \
    SSL_CERT_DIR=/etc/rancher/ssl \
    ETCD_UNSUPPORTED_ARCH= \
    CATTLE_BASE_REGISTRY= \
    RANCHER_VERSION_TYPE= \
    CATTLE_SERVER_VERSION=v2.15.4 \
    CATTLE_AGENT_IMAGE=registry.rancher.com/rancher/rancher-agent:v2.15.4 \
    CATTLE_SERVER_IMAGE=readystack/rancher
VOLUME /var/lib/rancher
VOLUME /var/lib/kubelet
VOLUME /var/lib/cni
VOLUME /var/log
EXPOSE 80 443
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/healthz || exit 1
ENV HOME=/home/rancher
USER rancher
ENTRYPOINT ["/usr/bin/rancher-entrypoint.sh"]
# >>> readystack OCI labels: strategies/rancher.json image_labels plus the standard OCI labels,
# the set a generated kit carries (gen_dockerfile.label_lines). Written by scripts/kit_migrations.py;
# scripts/retarget.py re-renders it with every retarget. Never edit it by hand.
LABEL org.opencontainers.image.licenses="Apache-2.0"
LABEL org.opencontainers.image.title="Rancher"
LABEL org.opencontainers.image.source="https://github.com/readystack-dev/rancher"
LABEL org.opencontainers.image.version="v2.15.4-CE-ubuntu24.04-r1"
LABEL org.opencontainers.image.revision="ce34ff101b71dce516e898cabc819d3fad87f4da"
LABEL readystack.upstream.source="https://github.com/rancher/rancher.git"
LABEL org.opencontainers.image.url="https://readystack.dev/products/rancher"
LABEL org.opencontainers.image.documentation="https://github.com/readystack-dev/rancher#readme"
LABEL org.opencontainers.image.authors="ReadyStack <contact@readystack.dev>"
LABEL org.opencontainers.image.vendor="ReadyStack.dev"
# <<< readystack OCI labels
