# wireguard-patch.awk -- the provider's WireGuard file turned into the one a session
# connects with. One program for both readers: 'wireguard patch <config>' prints its
# output, the session patch of 'wireguard start' writes it into the session directory.
#   - PostUp/PostDown lines that call resolvconf go: DNS belongs to the DNS phase.
#   - hooks = strip: every other PreUp/PostUp/PreDown/PostDown line goes too and is
#     named on stderr -- wg-quick runs such a line as root, and the file came from
#     somewhere else. hooks = keep: they pass through.
#   - keepalive > 0 and no PersistentKeepalive in the file: the line is appended (it
#     lands in the last [Peer] section; a value the file sets itself always wins).
#   - ipv6 = strip: every IPv6 element leaves the lists of Address and DNS, and each
#     one is named on stderr ('# wireguard patch: ...'); a DNS line left empty goes,
#     an Address line left empty is an error (exit 1: the file has no IPv4 address).
#     AllowedIPs stays as it is: '::/0' there routes IPv6 into the tunnel, where it
#     ends -- on a host without IPv6 that is the wanted direction for a stray packet.
#   - ipv6 = keep: the lists pass through untouched.
#   - secrets = redact: the values of PrivateKey and PresharedKey show as <redacted> --
#     the preview's output is kept in the trace; secrets = keep: they pass through
#     (the session patch, which writes from file to file).
#   awk -v keepalive=<seconds> -v ipv6=<keep|strip> -v hooks=<keep|strip> -v secrets=<keep|redact> -f wireguard-patch.awk <config>
function trim(s) {
        sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s)
        return s
}
BEGIN {
        if (ipv6 != "keep" && ipv6 != "strip") {
                printf "# Error: wireguard patch: ipv6 is '%s' (keep or strip)\n", ipv6 > "/dev/stderr"
                failed = 1
                exit 1
        }
        if (hooks != "keep" && hooks != "strip") {
                printf "# Error: wireguard patch: hooks is '%s' (keep or strip)\n", hooks > "/dev/stderr"
                failed = 1
                exit 1
        }
        if (secrets != "keep" && secrets != "redact") {
                printf "# Error: wireguard patch: secrets is '%s' (keep or redact)\n", secrets > "/dev/stderr"
                failed = 1
                exit 1
        }
}
{
        eq = index($0, "=")
        key = (eq > 0) ? tolower(trim(substr($0, 1, eq - 1))) : ""
}
(key == "postup" || key == "postdown") && /resolvconf/ { next }
hooks == "strip" && (key == "preup" || key == "postup" || key == "predown" || key == "postdown") {
        printf "# wireguard patch: %s taken out (VPN_SWITCH_HOOKS_wireguard is strip): %s\n", trim(substr($0, 1, eq - 1)), trim(substr($0, eq + 1)) > "/dev/stderr"
        next
}
key == "persistentkeepalive" { seen = 1 }
ipv6 == "strip" && (key == "address" || key == "dns") {
        name = trim(substr($0, 1, eq - 1))
        n = split(substr($0, eq + 1), item, ",")
        kept = ""
        for (i = 1; i <= n; i++) {
                v = trim(item[i])
                if (v == "") continue
                if (index(v, ":") > 0) {
                        printf "# wireguard patch: %s %s taken out (VPN_SWITCH_IPV6_wireguard is strip)\n", name, v > "/dev/stderr"
                        continue
                }
                kept = (kept == "") ? v : kept ", " v
        }
        if (kept == "") {
                if (key == "address") {
                        printf "# Error: wireguard patch: no IPv4 address is left in '%s'\n", $0 > "/dev/stderr"
                        failed = 1
                        exit 1
                }
                next
        }
        print name " = " kept
        next
}
secrets == "redact" && (key == "privatekey" || key == "presharedkey") {
        print trim(substr($0, 1, eq - 1)) " = <redacted>"
        next
}
{ print }
END {
        if (failed) exit 1
        if (keepalive + 0 > 0 && !seen)
                print "PersistentKeepalive = " keepalive
}
