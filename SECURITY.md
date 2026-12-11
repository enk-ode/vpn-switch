# Security Policy

vpn-switch generates and runs shell commands that configure VPNs, firewalls,
and DNS — frequently with elevated privileges — so security reports are taken
seriously.

## Reporting a vulnerability

Please report vulnerabilities **privately**. Do not open a public issue for a
security problem.

Preferred channel: GitHub's private vulnerability reporting — the **Security**
tab → **Report a vulnerability** on
<https://github.com/enk-ode/vpn-switch>. This keeps the report
private until a fix is available.

Please include enough detail to reproduce: the affected command(s), your OS and
version, the relevant configuration shape (with keys and credentials redacted),
and the impact you observed.

## Areas of particular interest

- Command or argument injection via configuration filenames, aliases, group
  names, or environment values.
- Privilege boundaries in the connect / disconnect phase scripts.
- Leakage of keys or credentials into logs, traces, or generated scripts.

## Trust assumptions

What vpn-switch relies on, and what it does not do. Read this before you
depend on it.

- **The kill switch is the host's, not vpn-switch's.** "Nothing leaves
  beside the tunnel" is a rule of the machine's own firewall ruleset, loaded
  at boot and in force whether vpn-switch runs or not. vpn-switch supplies
  only what changes with a connection: the firewall phase writes the tunnel
  servers, the tunnel's DNS server and the interface into the tables and
  the macro the ruleset reads (pf: `vpn_remotes`, `vpn_dns`,
  `/etc/pf.macros/interfaces`) and reloads it. A ruleset that does not block
  by default outside the tunnel is not made safe by vpn-switch, and the
  backend `none` writes nothing at all. A block that a connection manager
  sets up itself lasts only as long as that program has run since boot;
  that is why it is not built here.
- **What runs as root is a generated script you can read first.** The
  engine and the database run as the user. Root is given to single terminal
  functions by pinning their interpreter (`sudo sh`, see TUTORIAL_SUDO.md);
  what they run is the session's `connect.sh` / `disconnect.sh`, written
  from the phase scripts. Whoever can write the database directory or the
  phase scripts decides what root runs at the next `start`: keep the
  database 0700 and the installed templates root-owned.
- **A provider file can carry commands.** WireGuard: the patch takes
  every `PreUp`/`PostUp`/`PreDown`/`PostDown` line out of the session copy
  and names it (`VPN_SWITCH_HOOKS_wireguard`, default `strip`); with `keep`
  `wg-quick` runs those lines as root. OpenVPN: `up` and `down` are always
  taken out, and the patch takes every other directive that starts a
  command or widens what may be started (`route-up`, `route-pre-down`,
  `ipchange`, `tls-verify`, `tls-crypt-v2-verify`, `auth-user-pass-verify`,
  `client-connect`, `client-crresponse`, `client-disconnect`,
  `learn-address`, `iproute`, `plugin`, `script-security`, `config`, and
  `dns-updown` with a command of its own) out of the session copy and
  names it (`VPN_SWITCH_HOOKS_openvpn`, default `strip`); with `keep`
  openvpn runs them as root before it drops its rights. The list follows
  openvpn(8) 2.7; a directive a later version adds is not in it. Look at
  `vpn-switch openvpn patch <config>` / `wireguard patch <config>` before
  the first start: it prints exactly what will be run with, and names on
  stderr what it took out.
- **The tunnel servers named by a file are allowed out.** The firewall
  phase puts the `Endpoint` / `remote` addresses of the started config into
  the table of permitted destinations. A file from an untrusted source
  opens a path to the addresses it names.
- **`start` succeeding means the commands succeeded.** For WireGuard that
  is `wg-quick up`; no handshake is awaited. A tunnel with a wrong key or
  an unreachable server is "up" and carries nothing, and a default-block
  ruleset then blocks everything, which is the safe direction.
- **No network calls.** vpn-switch contacts no service of its own accord:
  no address lookup, no update check, no telemetry.
- **Credentials.** The OpenVPN credentials file lives outside the database
  (0600, the user's); a session keeps its path, never its content, and no
  export carries it. WireGuard private keys are in the imported files, in
  the database, and travel with a full export.
- **Not audited** by a third party.

## Supported versions

Before 1.0, only the latest `main` is supported. From 1.0 onward, security
fixes target the most recent released version.
