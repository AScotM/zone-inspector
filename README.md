# Firewalld Zone Inspector

A lightweight, read-only Bash utility for inspecting active firewalld zones, permitted ports, service definitions and listening network sockets on Linux.

Designed for Fedora, RHEL, Rocky Linux, AlmaLinux, CentOS Stream and other firewalld-based distributions.

## Features

- Detects whether firewalld is installed and running.
- Identifies the default firewall zone.
- Enumerates active zones and associated interfaces or source networks.
- Displays each active zone's runtime configuration, including explicitly permitted ports, services, rich rules and forwarding settings.
- Retrieves definitions of permitted services, including their associated ports and protocols.
- Lists local listening TCP and UDP sockets and available process information using `ss`.
- Includes the default zone even when it has no explicitly assigned interfaces.
- Makes no changes to firewall rules or system configuration.

## Requirements

- Bash 4 or later
- firewalld (`firewall-cmd`)
- iproute (`ss`)
- Standard Linux utilities: `awk` and `hostname`

On Fedora and compatible distributions, install missing dependencies if required:

```bash
sudo dnf install firewalld iproute gawk hostname
```

The script expects firewalld to be running. It will not start, enable or reconfigure the firewall.

## Usage

```bash
chmod +x zone-inspector.sh
sudo ./zone-inspector.sh
```

Elevated privileges are recommended for complete socket process information. The script does not invoke sudo internally.

Save an inspection report:

```bash
sudo ./zone-inspector.sh > firewall-report.txt
```

## Example output

Illustrative output, abbreviated:

```text
=== FIREWALL ZONE INSPECTOR ===
Host:         linux-server
Default zone: public

--- Active zones and bindings ---
public (default)
  interfaces: eth0

--- Runtime configuration: public ---
public (active)
  target: default
  interfaces: eth0
  services: ssh
  ports: 8080/tcp

--- Allowed service definitions: public ---
ssh
  ports: 22/tcp

--- Local listening TCP and UDP sockets ---
...
```

## Technical overview

The utility queries firewalld's runtime state through its native command-line interface:

```bash
firewall-cmd --state
firewall-cmd --get-default-zone
firewall-cmd --get-active-zones
firewall-cmd --zone=public --list-all
firewall-cmd --zone=public --list-services
firewall-cmd --info-service=ssh
ss -lntup
```

Zone names are extracted from the active-zone listing, and service definitions are queried separately so service-based allowances are visible alongside explicitly configured port rules.

## Scope and limitations

A permitted firewall port is not necessarily a listening socket. Likewise, a local listening socket is not necessarily externally reachable.

The report describes runtime firewalld zone configuration and sockets in the current network namespace. It is not a complete packet-filter audit, recursive service expansion, container-network inspection or remote port scan. Firewalld policies, additional nftables rules, NAT, routing, interface bindings and upstream firewalls may affect effective reachability.

The script does not compare runtime rules against permanent configuration. Results are collected sequentially; changes during execution may affect consistency.

## License

GNU General Public License, version 3 or (at your option) any later version.

SPDX-License-Identifier: GPL-3.0-or-later
