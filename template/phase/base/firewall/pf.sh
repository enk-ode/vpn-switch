#!/bin/sh
#
# SPDX-License-Identifier: BSD-2-Clause
#
# Copyright (c) 2026 Dr. Johannes Brügmann
#
# FreeBSD Packet Filter (PF) - Default firewall backend
#
# Available context variables (expanded at generation time):
#   $dns_server  - VPN DNS server IP address
#   $remote_ips  - VPN server IPs (space-separated)
#   $interface   - Network interface (wg0, tun0, etc.)

# Update PF macros for interface
cat > "$VPN_SWITCH_INTERFACES_MACRO" <<PFEOF
ext_if = "$VPN_SWITCH_EXT_IF"
vpn_if = "$interface"
PFEOF

# Update PF table for VPN DNS
cat > /etc/pf.tables/vpn_dns <<PFEOF
$dns_server
PFEOF

# Update PF table for VPN remotes
cat > /etc/pf.tables/vpn_remotes <<PFEOF
$remote_ips
PFEOF

# Reload PF configuration
pfctl -f /etc/pf.conf
