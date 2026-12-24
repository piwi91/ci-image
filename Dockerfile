FROM docker:29.10.2-cli@sha256:cc8dfc3346c62e18fef4a763004e6a4a09edbe23c2796b5a531bc416fea27439 AS docker

FROM node:24.24.0-bookworm-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202

LABEL org.opencontainers.image.source="https://github.com/piwi91/ci-image" \
      org.opencontainers.image.description="Small job image for act-based GitHub and Forgejo Actions runners" \
      org.opencontainers.image.licenses="MIT"

# libatomic1: the official Node.js 26 binaries, as actions/setup-node installs them, need it.
# Versions stay open so every rebuild picks up security updates.
# hadolint ignore=DL3008
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bzip2 ca-certificates curl file git jq libatomic1 make openssh-client openssl patch \
      procps python3 sudo unzip xz-utils zip zstd \
 && rm -rf /var/lib/apt/lists/*

COPY --from=docker /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker /usr/local/libexec/docker/cli-plugins/docker-buildx /usr/local/libexec/docker/cli-plugins/docker-buildx

# No USER: act-based runners expect root.
