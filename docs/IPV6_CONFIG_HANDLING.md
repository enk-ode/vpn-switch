# IPv6 elements in WireGuard configs

Status: built 2026-12-02 (opened 2026-08-02)

## Problem

Providers ship dual-stack WireGuard files (seen from July 2026, e.g.
ProtonVPN):

```
Address = 10.2.0.2/32, 2a07:b944::2:2/128
DNS = 10.2.0.1, 2a07:b944::2:1
```

On a host without IPv6 the interface cannot take the IPv6 address and the
tunnel does not come up.

## What was built

`VPN_SWITCH_IPV6_wireguard`, `keep` (default) or `strip`; see the variable's
template and `vpn-switch help wireguard patch`.

- **Where:** in the patch of the session copy, not at import. The imported
  file stays the provider's; the same file serves a host with IPv6 and one
  without, and a laptop that changes networks changes one variable.
- **No detection.** Whether a host "has IPv6" is a question with several
  answers (link-local only, disabled per interface, blocked by the
  firewall). The database says what is wanted; the tool does not guess.
- **Not silent.** Every element taken out is named on stderr; a file whose
  only address is IPv6 is refused.
- **AllowedIPs stays.** `::/0` keeps routing IPv6 into the tunnel.
- **Tests:** `test_wireguard_patch_ipv6` (keep, strip, IPv6-only file,
  invalid value).

## Left open

- The firewall table `vpn_dns` takes the first DNS line as it stands; with
  `keep` and a dual-stack DNS line that is a list, not one address.
- OpenVPN files (`ifconfig-ipv6`, `route-ipv6`) are not looked at.
