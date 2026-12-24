# ci-image

A small job image for CI runners that run GitHub or Forgejo Actions jobs in a container (act-based runners).

`ghcr.io/piwi91/ci-image`, linux/amd64 only. Runs as root, because act-based runners expect that.

## Tools

- Node.js (an LTS release) and npm
- Docker CLI and buildx (no daemon)
- Python 3 (no pip)
- bzip2, ca-certificates, curl, file, git, jq, make, openssh-client, openssl, patch, procps, sudo, unzip, xz, zip, zstd

Left out on purpose: gcc, pip and Docker Compose. Install them in the job that needs them.

## Tags

- `latest`: the newest build.
- `YYYYMMDD-N`: build date and workflow run number.

Each published build has a GitHub release, named after its date tag, with the image digest. Use the release date to wait a while before you update.

The image is rebuilt on every push to `main` and once a week, to pick up security updates.

Renovate updates the pinned versions. It merges its own pull requests when CI passes, 3 days after a release.

## Pin by digest

Tags can move. Pin the digest:

```sh
docker buildx imagetools inspect ghcr.io/piwi91/ci-image:latest
```

Then use `ghcr.io/piwi91/ci-image:latest@sha256:<digest>`.

## Make targets

| Target | Does |
|---|---|
| `make check` | Lint the Dockerfile and shell scripts |
| `make test` | Build the image and test it |
| `make login` | Log in to ghcr.io with `GITHUB_TOKEN` and `GITHUB_ACTOR` |
| `make push TAG=...` | Push the tested image as `TAG` and `latest` |
| `make release TAG=...` | Create the GitHub release for a pushed `TAG` |
| `make hooks` | Run `make check` before every `git push` |

## License

[MIT](LICENSE)
