#!/bin/sh
#
# SPDX-License-Identifier: BSD-2-Clause
#
# Copyright (c) 2026 Dr. Johannes Brügmann
#
# Handshake phase for WireGuard connection
# 'wg-quick up' ending with 0 says the interface is configured, not that
# the peer answered: a wrong key or an unreachable server gives an
# interface that carries nothing. This phase waits for the first handshake
# and, when none comes, takes the connection down again and fails.
# Not in the default list: VPN_SWITCH_PHASES_CONNECT "firewall vpn handshake dns"
#
# Environment:
#   VPN_SWITCH_HANDSHAKE_TIMEOUT  seconds to wait for the first handshake
#   (details: vpn-switch help env <VAR>)

# Unpack context variables (for generation-time expansion)
eval "$VPN_SWITCH_CONTEXT_CONNECT"

case "$1" in
    verify)
        cat <<'EOF'
# Verify function for handshake phase
verify_handshake() {
    local step="$1"
    local exit_code="$2"

    case "$step" in
        prepare)
            if [ "$exit_code" -ne 0 ]; then
                echo "ERROR: handshake prepare failed (the timeout is not a number of seconds)" >&2
                exit 1  # Fatal
            fi
            ;;
        execute)
            if [ "$exit_code" -ne 0 ]; then
                echo "ERROR: no handshake on $interface: the peer did not answer (key, endpoint, route to it)" >&2
                echo "ERROR: taking the connection down again" >&2
                sh "$session_dir/disconnect.sh" || true
                exit 1  # Fatal
            fi
            echo "✓ Handshake on $interface" >&2
            ;;
    esac
}
EOF
        ;;

    prepare)
        cat <<EOF
echo "==> Phase: handshake (prepare)" >&2
handshake_timeout="$VPN_SWITCH_HANDSHAKE_TIMEOUT"
case "\$handshake_timeout" in
    ''|*[!0-9]*) verify_handshake prepare 1 ;;
    *) verify_handshake prepare 0 ;;
esac
EOF
        ;;

    execute)
        cat <<'EOF'
echo "==> Phase: handshake (execute)" >&2
# A peer that answered has a handshake time other than 0. The injected
# PersistentKeepalive makes the interface speak first; without one the
# first packet into the tunnel does.
handshake_waited=0
handshake_exit=1
while [ "$handshake_waited" -le "$handshake_timeout" ]; do
    if $wg show "$interface" latest-handshakes 2>/dev/null | awk '$2 + 0 > 0 { seen = 1 } END { exit seen ? 0 : 1 }'; then
        handshake_exit=0
        break
    fi
    sleep 1
    handshake_waited=$((handshake_waited + 1))
done
verify_handshake execute $handshake_exit
EOF
        ;;

    *)
        echo "Usage: $0 {verify|prepare|execute}" >&2
        exit 1
        ;;
esac
