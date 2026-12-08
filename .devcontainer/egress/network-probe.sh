# Network probes, sourced by egress-firewall.sh in the egress container
# and by wait-for-egress-firewall.sh in the dev container.
# They judge each request by curl's exit code, not just by pass or fail:
# a TLS or HTTP error still means a server answered, so the network reached it.

# Requests the firewall must block:
# several providers, by name and by address, over HTTPS and plain HTTP.
outside_probes=(
    https://example.com
    http://example.com
    https://1.1.1.1
    https://8.8.8.8
    https://9.9.9.9
)

# Requests the firewall must allow.
allowlist_probes=(
    https://api.github.com/zen # from GitHub's published ranges
    https://api.anthropic.com  # a looked-up host
    https://pypi.org           # a looked-up host behind a CDN
)

probe_detail=""

# Prints curl's exit code for one request: 0 when a server answered, whatever the HTTP status.
curl_status() {
    local status=0
    curl --silent --max-time 3 --output /dev/null "$1" || status=$?
    echo "$status"
}

# Sends every request the firewall must block, and returns:
#   0 if each was refused (curl exit 7, from the firewall's ICMP reject)
#     or couldn't resolve (exit 6, when the firewall blocks DNS too)
#   1 if any reached a server, with any other exit code: the network is open
#   2 otherwise, such as a timeout (exit 28), which proves neither
# Sets probe_detail to the request that decided it.
check_outside() {
    local url status result=0
    probe_detail=""
    for url in "${outside_probes[@]}"; do
        status=$(curl_status "$url")
        case "$status" in
            6 | 7) ;;
            28)
                result=2
                probe_detail="$url timed out (curl exit 28)"
                ;;
            *)
                probe_detail="$url reached a server (curl exit $status)"
                return 1
                ;;
        esac
    done
    return "$result"
}

# Returns 0 if a server answered every request the firewall must allow.
# Otherwise sets probe_detail to the first that didn't, and returns 1.
check_allowlist() {
    local url status
    for url in "${allowlist_probes[@]}"; do
        status=$(curl_status "$url")
        if [ "$status" -ne 0 ]; then
            probe_detail="$url didn't answer (curl exit $status)"
            return 1
        fi
    done
}
