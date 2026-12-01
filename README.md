# riecoin

The Dockerfiles, Compose sample, and documentation in this repository are MIT licensed (see `LICENSE`). The upstream daemon binaries retain their upstream license; the upstream license text is included at `/usr/share/doc/riecoin/upstream-COPYING` in the image and in `licenses/upstream-COPYING` here.

Runtime image for the official riecoin daemon using upstream prebuilt binaries. No coin source compilation.

- Source: https://github.com/RiecoinTeam/Riecoin
- Release: 2606
- Image: `ghcr.io/arqop/riecoin:v2606` (`linux/amd64`)
- Runtime: UID/GID 10001, home `/home/riecoin`, data `/home/riecoin/.riecoin`
- P2P `28333`; RPC `28332` remains container-local.

## Run

Copy `compose.yaml` and `riecoin.conf.example` to a host directory, rename the example to `riecoin.conf`, then run `docker compose up -d`. The config must be readable by UID 10001 and the data directory writable by UID 10001. For a config without secrets, mode 0644 works; otherwise arrange readable ownership and restrictive permissions.

The config explicitly binds P2P to IPv4 `0.0.0.0`. A published port alone does not make a daemon listen on an external interface. The sample does not publish RPC. RPC loopback is used by the CLI healthcheck.

## Publish

The Dockerfile pins and SHA-256 verifies each upstream binary archive (both Unitus binaries are verified separately). Push a version tag such as `v2606` to build and publish the version plus `latest` to GHCR. The daemon runs directly as the entrypoint; it uses the matching home and data paths without a wrapper script.
