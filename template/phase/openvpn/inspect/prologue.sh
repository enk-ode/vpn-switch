#!/bin/sh
#
# SPDX-License-Identifier: BSD-2-Clause
#
# Copyright (c) 2026 Dr. Johannes Brügmann
#
# OpenVPN inspect prologue - Variable definitions for inspect mode
# Outputs only variable definitions (no shebang, no isolation in output)

# Unpack context from environment
eval "$VPN_SWITCH_CONTEXT_CONNECT"

# Output variable definitions
cat <<'EOF'
# Programs (from VPN_SWITCH_BINARY_* at generation time)
EOF
cat <<EOF
pfctl="$VPN_SWITCH_BINARY_pfctl"
openvpn="$VPN_SWITCH_BINARY_openvpn"
install="$VPN_SWITCH_BINARY_install"
resolvconf_up="$VPN_SWITCH_BINARY_ovpn_resolvconf_up"
resolvconf_down="$VPN_SWITCH_BINARY_ovpn_resolvconf_down"
ifconfig_cmd="$EXAMINE_NETWORK_INTERFACE_EXISTS"

# Standard context
session_dir="$VPN_SESSION_DIR"
protocol="openvpn"
interface="$VPN_INTERFACE"
config_path="$VPN_CONFIG_FILE"

# OpenVPN-specific context
dns_server="$VPN_DNS_SERVER"
remote_ips="$VPN_REMOTE_IPS"
EOF
