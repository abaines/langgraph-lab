#!/bin/bash
# The dev container's first command, before anything else runs there.
# Exits with an error as soon as the network looks open,
# and waits up to 30 seconds for the egress firewall to finish its allowlist,
# so the dev container never keeps running on an open network.
set -uo pipefail

source /usr/local/lib/network-probe.sh

# The egress container locks the network down in its first step,
# so an open network after a few seconds means it isn't running.
grace_seconds=5
deadline_seconds=30

while [ "$SECONDS" -lt "$deadline_seconds" ]; do
    check_outside
    outside=$?
    if [ "$outside" -eq 1 ] && [ "$SECONDS" -ge "$grace_seconds" ]; then
        echo "wait-for-egress-firewall: $probe_detail, so dev won't start" >&2
        exit 1
    fi
    if [ "$outside" -eq 0 ] && check_allowlist; then
        echo "wait-for-egress-firewall: the firewall is on"
        exit 0
    fi
    sleep 1
done
echo "wait-for-egress-firewall: the firewall isn't on ($probe_detail), so dev won't start" >&2
exit 1
