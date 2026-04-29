FROM debian:bookworm-slim

ARG TARGETARCH
ARG CODEX_VERSION
ARG CODEX_AMD64_URL
ARG CODEX_ARM64_URL

LABEL org.opencontainers.image.title="codex-docker" \
      org.opencontainers.image.description="Docker image for OpenAI Codex CLI built from official GitHub Release binaries." \
      org.opencontainers.image.source="https://github.com/MG5921MY/codex-docker" \
      org.opencontainers.image.licenses="Apache-2.0"

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    tar \
    && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) \
        asset_url="${CODEX_AMD64_URL}"; \
        archive_entry="codex-x86_64-unknown-linux-musl"; \
        ;; \
      arm64) \
        asset_url="${CODEX_ARM64_URL}"; \
        archive_entry="codex-aarch64-unknown-linux-musl"; \
        ;; \
      *) \
        echo "Unsupported TARGETARCH: ${TARGETARCH}" >&2; \
        exit 1; \
        ;; \
    esac; \
    test -n "${CODEX_VERSION}"; \
    test -n "${asset_url}"; \
    curl -fsSL "${asset_url}" -o /tmp/codex.tar.gz; \
    tar -xzf /tmp/codex.tar.gz -C /usr/local/bin "${archive_entry}"; \
    mv "/usr/local/bin/${archive_entry}" /usr/local/bin/codex; \
    chmod +x /usr/local/bin/codex; \
    rm -f /tmp/codex.tar.gz; \
    codex --version

COPY THIRD_PARTY_NOTICES.md /licenses/THIRD_PARTY_NOTICES.md
COPY LICENSE-APACHE-2.0.txt /licenses/OpenAI-Codex-Apache-2.0.txt
COPY NOTICE-OpenAI-Codex.txt /licenses/OpenAI-Codex-NOTICE.txt

ENV RUST_LOG=codex_core=info,codex_tui=info,codex_rmcp_client=info

WORKDIR /workspace
ENTRYPOINT ["codex"]
