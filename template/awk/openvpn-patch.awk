# openvpn-patch.awk -- the provider's OpenVPN file turned into the one a session
# connects with. One program for both readers: 'openvpn patch <config>' prints its
# output, the session patch of 'openvpn start' writes it into the session directory.
#   - up and down go, always: DNS and routes belong to the phases, and a session
#     must not end because a provider's script failed. One that names a resolv
#     script goes silently, any other is named on stderr.
#   - hooks = strip: every other directive that starts a command or widens what
#     may be started goes too and is named on stderr -- openvpn runs such a
#     command as root before it drops its rights, and the file came from somewhere
#     else. The directives (openvpn(8) 2.7, SCRIPT HOOKS and beside it):
#     auth-user-pass-verify client-connect client-crresponse client-disconnect
#     ipchange learn-address route-up route-pre-down tls-verify
#     tls-crypt-v2-verify iproute plugin script-security, config (a second file
#     this patch never reads), and dns-updown with a command of its own (disable
#     and force are no commands). hooks = keep: they pass through.
#   - dev, writepid: set to iface and pidfile (rewritten where the file has them,
#     appended where not); daemon appended where the file has none.
#   - user, group, dnsupdown: a value that is not empty is set the same way; an
#     empty one leaves the file's line alone.
#   - credentials not empty: a bare auth-user-pass line names that file; a line
#     that names a file already stays.
#   - Inline blocks (<ca> ... </ca>) pass through unread.
#   - secrets = redact: the content of an inline block that holds a secret (key,
#     tls-auth, tls-crypt, tls-crypt-v2, secret, pkcs12, auth-user-pass,
#     http-proxy-user-pass, askpass) shows as one line <redacted> -- the preview's
#     output is kept in the trace; secrets = keep: it passes through (the session
#     patch, which writes from file to file).
#   awk -v iface=<name> -v pidfile=<path> -v credentials=<path|> -v user=<name|> \
#       -v group=<name|> -v dnsupdown=<value|> -v hooks=<keep|strip> -v secrets=<keep|redact> -f openvpn-patch.awk <config>
function trim(s) {
        sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s)
        return s
}
BEGIN {
        if (hooks != "keep" && hooks != "strip") {
                printf "# Error: openvpn patch: hooks is '%s' (keep or strip)\n", hooks > "/dev/stderr"
                failed = 1
                exit 1
        }
        if (secrets != "keep" && secrets != "redact") {
                printf "# Error: openvpn patch: secrets is '%s' (keep or redact)\n", secrets > "/dev/stderr"
                failed = 1
                exit 1
        }
        m = split("key tls-auth tls-crypt tls-crypt-v2 secret pkcs12 auth-user-pass http-proxy-user-pass askpass", sword, " ")
        for (i = 1; i <= m; i++) secretblock[sword[i]] = 1
        n = split("auth-user-pass-verify client-connect client-crresponse client-disconnect ipchange learn-address route-up route-pre-down tls-verify tls-crypt-v2-verify iproute plugin script-security config", word, " ")
        for (i = 1; i <= n; i++) command[word[i]] = 1
}
block != "" {
        closing = (trim($0) == "</" block ">")
        if (closing || secrets == "keep" || !(block in secretblock)) print
        else if (!masked) { print "<redacted>"; masked = 1 }
        if (closing) { block = ""; masked = 0 }
        next
}
{
        line = trim($0)
        key = ""; rest = ""
        if (line ~ /^<[^\/][^>]*>$/) {
                block = substr(line, 2, length(line) - 2)
                print
                next
        }
        if (line != "" && line !~ /^[#;]/) {
                sub(/^--/, "", line)
                key = line; sub(/[ \t].*$/, "", key)
                rest = trim(substr(line, length(key) + 1))
        }
}
key == "up" || key == "down" {
        if (rest !~ /resolv/)
                printf "# openvpn patch: %s taken out (up and down belong to the phases): %s\n", key, rest > "/dev/stderr"
        next
}
hooks == "strip" && ((key in command) || (key == "dns-updown" && dnsupdown == "" && rest != "disable" && rest != "force")) {
        printf "# openvpn patch: %s taken out (VPN_SWITCH_HOOKS_openvpn is strip): %s\n", key, rest > "/dev/stderr"
        next
}
key == "dev" { print "dev " iface; has_dev = 1; next }
key == "daemon" { print; has_daemon = 1; next }
key == "writepid" { print "writepid " pidfile; has_writepid = 1; next }
key == "user" && user != "" { print "user " user; has_user = 1; next }
key == "group" && group != "" { print "group " group; has_group = 1; next }
key == "dns-updown" && dnsupdown != "" { print "dns-updown " dnsupdown; has_dnsupdown = 1; next }
key == "auth-user-pass" && rest == "" && credentials != "" { print "auth-user-pass " credentials; next }
{ print }
END {
        if (failed) exit 1
        if (!has_dev) print "dev " iface
        if (!has_daemon) print "daemon"
        if (!has_writepid) print "writepid " pidfile
        if (user != "" && !has_user) print "user " user
        if (group != "" && !has_group) print "group " group
        if (dnsupdown != "" && !has_dnsupdown) print "dns-updown " dnsupdown
}
