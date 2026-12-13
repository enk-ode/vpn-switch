#!/bin/sh
#
# SPDX-License-Identifier: BSD-2-Clause
#
# Copyright (c) 2026 Dr. Johannes Brügmann
#
# WireGuard DNS inspect - Diagnostic output for DNS configuration

cat <<'EOF'
echo "### DNS Phase"
echo "DNS Server (from config): $dns_server"
echo ""
echo "Current DNS Configuration:"
cat /etc/resolv.conf 2>/dev/null || echo "⚠ Cannot read /etc/resolv.conf"
echo ""
echo "Resolvconf Helper Status:"
if command -v "$resolvconf_up" >/dev/null 2>&1; then
    echo "✓ $resolvconf_up available"
else
    echo "⚠ $resolvconf_up not found (DNS may not be configured)"
fi
EOF
