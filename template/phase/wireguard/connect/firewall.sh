#!/bin/sh
#
# SPDX-License-Identifier: BSD-2-Clause
#
# Copyright (c) 2026 Dr. Johannes Brügmann
#
# Firewall phase for WireGuard connection
# Configures PF packet filter with VPN DNS and remote endpoints
#
# Environment:
#   VPN_SWITCH_EXT_IF            external interface the PF rules anchor on
#   VPN_SWITCH_PF_CONF           pf configuration that is loaded (pf_conf of the prologue)
#   VPN_SWITCH_INTERFACES_MACRO  file the interface macros are written to
#   VPN_SWITCH_VPN_DNS_TABLE     file of the pf table vpn_dns
#   VPN_SWITCH_VPN_REMOTES_TABLE file of the pf table vpn_remotes
#   (details: vpn-switch help env <VAR>)

# Unpack context variables (for generation-time expansion)
eval "$VPN_SWITCH_CONTEXT_CONNECT"

case "$1" in
    verify)
        cat <<'EOF'
# Verify function for firewall phase
verify_firewall() {
    local step="$1"
    local exit_code="$2"

    case "$step" in
        prepare)
            if [ "$exit_code" -ne 0 ]; then
                echo "ERROR: Firewall prepare failed (pfctl not available)" >&2
                exit 1  # Fatal - can't proceed without firewall
            fi
            echo "✓ Firewall prerequisites met" >&2
            ;;
        execute)
            if [ "$exit_code" -ne 0 ]; then
                echo "ERROR: Firewall configuration failed" >&2
                exit 1  # Fatal
            fi
            echo "✓ Firewall configured successfully" >&2
            ;;
    esac
}

EOF
        cat <<EOF
write_firewall_file() {
    local tmp
    tmp=\$(mktemp '$VPN_SWITCH_BASE/.tmp/firewall.XXXXXX') || return 1
    cat > "\$tmp" || { rm -f "\$tmp"; return 1; }
    \$install -m 0644 -o root -g wheel "\$tmp" "\$1" || { rm -f "\$tmp"; return 1; }
    rm -f "\$tmp"
}
EOF
        ;;

    prepare)
        cat <<'EOF'
echo "==> Phase: firewall (prepare)" >&2
# Firewall prepare step - verification happens in execute
verify_firewall prepare 0
EOF
        ;;

    execute)
        for name in VPN_SWITCH_EXT_IF VPN_SWITCH_INTERFACES_MACRO VPN_SWITCH_VPN_DNS_TABLE VPN_SWITCH_VPN_REMOTES_TABLE; do
            eval "value=\$$name"
            [ -n "$value" ] && continue
            printf 'echo "ERROR: %s is not set" >&2\nverify_firewall execute 1\n' "$name"
            exit 0
        done
        cat <<EOF
echo "==> Phase: firewall (execute)" >&2

write_firewall_file "$VPN_SWITCH_INTERFACES_MACRO" <<'PFEOF' || verify_firewall execute 1
ext_if = "$VPN_SWITCH_EXT_IF"
vpn_if = "$VPN_INTERFACE"
PFEOF

write_firewall_file "$VPN_SWITCH_VPN_DNS_TABLE" <<'PFEOF' || verify_firewall execute 1
$VPN_DNS_SERVER
PFEOF

write_firewall_file "$VPN_SWITCH_VPN_REMOTES_TABLE" <<'PFEOF' || verify_firewall execute 1
$VPN_REMOTE_IPS
PFEOF

\$pfctl -f "\$pf_conf"
verify_firewall execute \$?
EOF
        ;;

    *)
        echo "Usage: $0 {verify|prepare|execute}" >&2
        exit 1
        ;;
esac
