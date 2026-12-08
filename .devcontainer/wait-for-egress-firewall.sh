#!/bin/bash
# The dev container's first command, before anything else runs there.
# Exits with an error as soon as the network looks open,
# and waits up to 30 seconds for the egress firewall to finish its allowlist,
# so the dev container never keeps running on an open network.
set -uo pipefail

# The egress container locks the network down in its first step,
# so an open network after a few seconds means it isn't running.
grace_seconds=5
deadline_seconds=30

network_open() {
    curl --silent --max-time 3 --output /dev/null https://example.com \
        || curl --silent --max-time 3 --output /dev/null https://1.1.1.1
}

allowlist_ready() {
    curl --fail --silent --max-time 3 --output /dev/null https://api.github.com/zen
}

while [ "$SECONDS" -lt "$deadline_seconds" ]; do
    if network_open; then
        if [ "$SECONDS" -ge "$grace_seconds" ]; then
            echo "wait-for-egress-firewall: the network is open, so dev won't start" >&2
            exit 1
        fi
    elif allowlist_ready; then
        echo "wait-for-egress-firewall: the firewall is on"
        exit 0
    fi
    sleep 1
done
echo "wait-for-egress-firewall: the firewall never finished its allowlist, so dev won't start" >&2
exit 1
