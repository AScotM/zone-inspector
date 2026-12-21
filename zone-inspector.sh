#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Read-only inspection of firewalld zones and local listening sockets.

set -euo pipefail
export LC_ALL=C

if ! command -v firewall-cmd >/dev/null 2>&1; then
    echo "Error: firewall-cmd is not installed." >&2
    exit 1
fi

if ! firewall-cmd --state >/dev/null 2>&1; then
    echo "Error: firewalld is not running or cannot be queried." >&2
    exit 1
fi

default_zone=$(firewall-cmd --get-default-zone)
active_zones=$(firewall-cmd --get-active-zones)

printf '\n=== FIREWALL ZONE INSPECTOR ===\n'
printf 'Host:         %s\n' "$(hostname)"
printf 'Default zone: %s\n' "$default_zone"

printf '\n--- Active zones and bindings ---\n'
if [[ -n "$active_zones" ]]; then
    printf '%s\n' "$active_zones"
else
    printf '%s\n' '(No active zone bindings reported.)'
fi

# Zone lines start at column one; interface/source bindings are indented.
mapfile -t zones < <(
    printf '%s\n' "$active_zones" |
        awk '/^[^[:space:]]/ {print $1}'
)

# The default zone also matters for interfaces without an explicit binding.
if [[ ! " ${zones[*]} " =~ " $default_zone " ]]; then
    zones+=("$default_zone")
fi

for zone in "${zones[@]}"; do
    printf '\n--- Runtime configuration: %s ---\n' "$zone"
    firewall-cmd --zone="$zone" --list-all

    services=$(firewall-cmd --zone="$zone" --list-services)
    if [[ -n "$services" ]]; then
        printf '\n--- Allowed service definitions: %s ---\n' "$zone"
        read -r -a service_names <<< "$services"
        for service in "${service_names[@]}"; do
            firewall-cmd --info-service="$service"
            printf '\n'
        done
    fi
done

printf '\n--- Local listening TCP and UDP sockets ---\n'
if command -v ss >/dev/null 2>&1; then
    ss -lntup
else
    printf '%s\n' 'ss is not installed (provided by iproute on Fedora).'
fi

printf '\nNote: Zone allowances do not prove external reachability.\n'
printf '%s\n' 'Other policies, forwarding, interface bindings and upstream firewalls may affect access.'
