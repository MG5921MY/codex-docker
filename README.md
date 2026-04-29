# codex-docker

Docker packaging for the official Codex CLI release binaries.

This repository watches `openai/codex` releases and publishes a multi-architecture image so users can run `codex` inside Docker without installing the CLI on the host.

## Why this layout

- Builds from the official GitHub Release binaries instead of `npm install -g @openai/codex`
- Keeps the image tag aligned with the actual Codex binary version
- Publishes `linux/amd64` and `linux/arm64`
- Tracks stable releases by default, with an optional `edge` channel for prereleases

## Image tags

- `ghcr.io/mg5921my/codex-cli:latest` -> latest stable release
- `ghcr.io/mg5921my/codex-cli:edge` -> latest prerelease
- `ghcr.io/mg5921my/codex-cli:<version>` -> exact Codex version

## Run with Docker Compose

1. Create a config file:

```bash
cp config/config.toml.example config/config.toml
```

2. Fill in your API credentials in `config/config.toml`.

3. Start an interactive Codex session:

```bash
docker compose run --rm codex
```

By default Compose uses `ghcr.io/mg5921my/codex-cli:latest`. Override it with:

```bash
CODEX_IMAGE=ghcr.io/mg5921my/codex-cli:edge docker compose run --rm codex
```

Runtime state is stored in the local `./.codex` directory by default so users can back it up directly.

## Run with docker run

```bash
docker run --rm -it \
  -v "$(pwd)":/workspace \
  -v "$(pwd)/.codex":/root/.codex \
  -v "$(pwd)/config/config.toml":/root/.codex/config.toml:ro \
  -w /workspace \
  ghcr.io/mg5921my/codex-cli:latest
```

## Automated builds

The workflow in `.github/workflows/codex-build.yml` runs every 6 hours and can also be started manually.

- Scheduled runs track the latest stable `openai/codex` release.
- Manual runs can target `stable`, `edge`, or a specific version.
- Builds publish to GitHub Container Registry as `ghcr.io/<owner>/codex-cli`.

## Compliance notes

This repository ships a wrapper image and does not modify the upstream Codex source code.

- Repository wrapper code: Apache-2.0
- Upstream Codex CLI: Apache-2.0

See `LICENSE`, `LICENSE-APACHE-2.0.txt`, `NOTICE-OpenAI-Codex.txt`, and `THIRD_PARTY_NOTICES.md`.
