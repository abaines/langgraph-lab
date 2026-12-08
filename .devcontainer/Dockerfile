# The dev container where coding agents work on this repo.
# Its network goes through the egress container's firewall (compose.yaml).
FROM python:3.12-slim-bookworm@sha256:44cf1793efa7c7a476bb0f2cff81443f4a072c90c1cb127e2924933daa3e8c64

RUN apt-get update \
    && apt-get install --yes --no-install-recommends \
        ca-certificates \
        curl \
        gh \
        git \
    && rm -rf /var/lib/apt/lists/*

# Commits made here are the agent's, so they're attributed to its GitHub account,
# with that account's no-reply address.
RUN git config --system user.name "abaines-agent" \
    && git config --system user.email "366246896+abaines-agent@users.noreply.github.com"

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
# This also turns off telemetry and error reporting,
# so the firewall doesn't need to allow their hosts.
ENV CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1

# A non-root user, so the agent can't change the system it runs on.
RUN useradd --create-home --uid 1000 --shell /bin/bash dev \
    && install --directory --owner dev --group dev /home/dev/.claude
ENV CLAUDE_CONFIG_DIR=/home/dev/.claude

# The same probes the egress container uses to check its own firewall.
COPY egress/network-probe.sh /usr/local/lib/network-probe.sh
COPY wait-for-egress-firewall.sh /usr/local/bin/wait-for-egress-firewall.sh
RUN chmod 0755 /usr/local/bin/wait-for-egress-firewall.sh
USER dev
