# The egress container: it sets the firewall for the network it shares with dev,
# then stays running to hold that network open.
# Same base image as dev, so the two share its layers.
FROM python:3.12-slim-bookworm@sha256:44cf1793efa7c7a476bb0f2cff81443f4a072c90c1cb127e2924933daa3e8c64

RUN apt-get update \
    && apt-get install --yes --no-install-recommends \
        ca-certificates \
        curl \
        iptables \
    && rm -rf /var/lib/apt/lists/*

COPY network-probe.sh /usr/local/lib/network-probe.sh
COPY egress-firewall.sh /usr/local/bin/egress-firewall.sh
RUN chmod 0755 /usr/local/bin/egress-firewall.sh
