#!/bin/bash
# The firewall for the network that the egress and dev containers share.
# It runs as root in the egress container when it starts.
#
# Allowed out: DNS to the container's own resolver,
# and HTTPS to GitHub and the hosts below.
# Everything else is rejected, from the script's first step:
# the allowlist is looked up behind the firewall, not before it.
# If any step fails, everything except loopback is blocked, DNS included.
set -euo pipefail

source /usr/local/lib/network-probe.sh

allowed_hosts=(
    api.anthropic.com            # Claude Code and the Claude API
    platform.claude.com          # Claude Code login
    pypi.org                     # Python package index
    files.pythonhosted.org       # Python package files
    update.code.visualstudio.com # VS Code server
    marketplace.visualstudio.com # VS Code extensions
    vscode.blob.core.windows.net # VS Code extensions
)

# Replaces the IPv4 rules: loopback and replies always, then the given rules,
# then reject everything else, so blocked requests fail fast instead of timing out.
set_rules() {
    iptables --policy OUTPUT DROP
    iptables --flush OUTPUT
    iptables --append OUTPUT --out-interface lo --jump ACCEPT
    iptables --append OUTPUT --match conntrack --ctstate ESTABLISHED,RELATED --jump ACCEPT
    local rule args
    for rule in "$@"; do
        # Each rule is one string of iptables arguments, separated by spaces.
        read -r -a args <<<"$rule"
        iptables --append OUTPUT "${args[@]}" --jump ACCEPT
    done
    iptables --append OUTPUT --jump REJECT --reject-with icmp-admin-prohibited
}

block_everything() {
    set_rules
    echo "egress-firewall: setup failed, so everything is blocked" >&2
}
trap 'if [ "$?" -ne 0 ]; then block_everything; fi' EXIT

# Nothing is allowed out over IPv6.
# If the container has no IPv6 firewall, it has no IPv6 network either.
if ip6tables --list OUTPUT >/dev/null 2>&1; then
    ip6tables --policy OUTPUT DROP
    ip6tables --flush OUTPUT
    ip6tables --append OUTPUT --out-interface lo --jump ACCEPT
fi

# Step 1: DNS to the container's resolver only.
mapfile -t resolvers < <(awk '$1 == "nameserver" && $2 !~ /:/ { print $2 }' /etc/resolv.conf)
dns_rules=()
for resolver in "${resolvers[@]}"; do
    dns_rules+=("--destination $resolver --protocol udp --dport 53")
    dns_rules+=("--destination $resolver --protocol tcp --dport 53")
done
set_rules "${dns_rules[@]}"

# Step 2: look up the allowlist's addresses.
https_rules=()
for host in api.github.com "${allowed_hosts[@]}"; do
    mapfile -t ips < <(getent ahostsv4 "$host" | awk '{ print $1 }' | sort -u)
    if [ "${#ips[@]}" -eq 0 ]; then
        echo "egress-firewall: can't resolve $host" >&2
        exit 1
    fi
    for ip in "${ips[@]}"; do
        https_rules+=("--destination $ip --protocol tcp --dport 443")
    done
    if [ "$host" = api.github.com ]; then
        github_api_ip=${ips[0]}
    fi
done

# Step 3: with those open, add GitHub's published address ranges.
# api.github.com answers each DNS lookup with a different address,
# so the request goes to the address step 2 allowed, not to a fresh lookup.
set_rules "${dns_rules[@]}" "${https_rules[@]}"
mapfile -t github_cidrs < <(
    curl --fail --silent --show-error --resolve "api.github.com:443:$github_api_ip" https://api.github.com/meta \
        | python3 -c 'import json, sys; m = json.load(sys.stdin); print("\n".join(sorted({c for k in ("web", "api", "git") for c in m[k] if ":" not in c})))'
)
if [ "${#github_cidrs[@]}" -eq 0 ]; then
    echo "egress-firewall: no IPv4 ranges in GitHub's meta API" >&2
    exit 1
fi
for cidr in "${github_cidrs[@]}"; do
    https_rules+=("--destination $cidr --protocol tcp --dport 443")
done
set_rules "${dns_rules[@]}" "${https_rules[@]}"

outside=0
check_outside || outside=$?
if [ "$outside" -ne 0 ]; then
    echo "egress-firewall: $probe_detail, so the rules aren't working" >&2
    exit 1
fi
if ! check_allowlist; then
    echo "egress-firewall: $probe_detail, so the allowlist isn't working" >&2
    exit 1
fi
echo "egress-firewall: on"
