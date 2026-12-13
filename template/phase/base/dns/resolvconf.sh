#!/bin/sh
#
# SPDX-License-Identifier: BSD-2-Clause
#
# Copyright (c) 2026 Dr. Johannes Brügmann
#
# FreeBSD resolvconf - Default DNS backend
#
# Available context variables (expanded at generation time):
#   $dns_server  - VPN DNS server IP address
#   $interface   - Network interface (wg0, tun0, etc.)
#   $resolvconf_up - resolvconf helper of the protocol

# Call resolvconf helper script
# The helpers are installed under <prefix>/sbin (VPN_SWITCH_BINARY_*_resolvconf_*)
$resolvconf_up $interface $dns_server
