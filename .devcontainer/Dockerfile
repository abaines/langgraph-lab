# The dev container where coding agents work on this repo.
# It has the tools only: there's no egress firewall yet,
# so run Claude Code here with its normal permission prompts.
FROM python:3.12-slim-bookworm@sha256:44cf1793efa7c7a476bb0f2cff81443f4a072c90c1cb127e2924933daa3e8c64

RUN apt-get update \
    && apt-get install --yes --no-install-recommends \
        ca-certificates \
        curl \
        gh \
        git \
    && rm -rf /var/lib/apt/lists/*

# Claude Code's native Linux x64 binary, taken straight from its npm platform package,
# pinned to one version and checked against the registry's SHA-512.
# This skips the npm wrapper package, which needs Node 22 and runs an install script.
ARG CLAUDE_CODE_VERSION=2.1.337
ARG CLAUDE_CODE_SHA512=59c7bf0000cf552b17e2dc55b1bb5a8d0f1d1e0a94668e493fa0ec913f750541c432c9f394ee28a1d64c5e973cb2496531f21d8fab37b1de8294643a79b9ce02
RUN curl --fail --silent --show-error --location \
        --output /tmp/claude-code.tgz \
        "https://registry.npmjs.org/@anthropic-ai/claude-code-linux-x64/-/claude-code-linux-x64-${CLAUDE_CODE_VERSION}.tgz" \
    && echo "${CLAUDE_CODE_SHA512}  /tmp/claude-code.tgz" | sha512sum --check --strict \
    && tar --extract --gzip --file /tmp/claude-code.tgz --directory /tmp package/claude \
    && install --mode 0755 /tmp/package/claude /usr/local/bin/claude \
    && rm -rf /tmp/claude-code.tgz /tmp/package

# Root owns the binary, so the version changes only here, not by self-update.
ENV DISABLE_AUTOUPDATER=1

# A non-root user, so the agent can't change the system it runs on.
RUN useradd --create-home --uid 1000 --shell /bin/bash dev \
    && install --directory --owner dev --group dev /home/dev/.claude
ENV CLAUDE_CONFIG_DIR=/home/dev/.claude
USER dev
