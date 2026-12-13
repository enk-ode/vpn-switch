# DESCRIPTION

**vpn-switch** is a POSIX-shell-based connection manager for WireGuard and
OpenVPN. It organises VPN configurations as a filesystem database (directories
group configurations by purpose, symlinks express defaults and named sessions)
and automates firewall and DNS integration via composable phase scripts.

The tool follows a combinator architecture: every command is one of three
function types (terminal, combinator, batch combinator), each outputs the
next rewrite step rather than executing side effects directly, and a small
set of interpreters controls execution. A terminal function without a pin of
its own is shown, not run, until the terminal interpreter is set to **sh**
(**vpn-switch help environment**), and every step of a command can be
inspected. See **ARCHITECTURE.md** for the full design rationale.

After installation (see **gmake install**, **INSTALL.md**), initialise a
per-user database with **vpn-switch bootstrap**, then **import**, **add**,
and **start** VPN configurations through the commands documented below.

## Concepts

**Database**
:   A per-user directory (default *$HOME/.vpn-switch/db*) holding imported
    configurations, environment overrides, active and saved sessions, and
    logs. Created once via **bootstrap**, kept in sync with the installed
    source via **sync**.

**Configuration**
:   A static *.conf* (WireGuard) or *.ovpn* (OpenVPN) file imported into
    the database. Lives under *wireguard/* or *openvpn/*, optionally grouped
    in subdirectories via **add** and **link**.

**Pair**
:   How a database moves to another machine: **export** *strategy* (redacted | full | minimized) writes a *dump* (the
    database as a script of its own commands) and a *bundle* (the files the
    dump names: configurations, keys, receipts) that travel apart. The bundle
    carries an attested *MANIFEST*, the dump carries a *seal* naming the
    bundle, and one OpenPGP key (**openpgp add**, pinned as
    *VPN_SWITCH_ARCHIVE_ATTEST_KEY*) signs both. **import** checks the pinned
    signer, the seal and the MANIFEST before anything lands, files a receipt
    (**provenance list**) and refuses a serial below the signer's last one
    (no downgrade). A dump without a signature by the pinned key is refused
    by **restore** too.

**Patch**
:   Provider configuration files are typically written for Linux — a WireGuard
    *.conf*, for example, embeds *PostUp*/*PostDown* hooks that call Linux's
    *resolvconf*. vpn-switch never runs the imported file as-is: at **start** it
    patches a session copy — taking out the DNS hooks (DNS is handled by the
    *dns* phase instead) and, for OpenVPN, setting the up/down scripts, daemon
    mode and interface — so one config works on FreeBSD and Linux alike.
    Preview the result with **wireguard patch** *config* or **openvpn patch**
    *config*.

**Session**
:   A runtime instance of a started VPN — one Unix process plus its metadata
    directory under *.session/\<PID\>/* (interface, protocol, cached
    connect/disconnect scripts). Sessions can be saved by **name** for
    later resumption via **session start \<name\>**.

**Phase**
:   A composable step in the connect/disconnect script (typically *firewall*,
    *vpn*, *dns*), run in order on connect and in reverse on disconnect. Each
    phase is generated from a swappable **backend** (firewall:
    *pf*/*ipfw*/*iptables*/*none*; dns:
    *resolvconf*/*unbound*/*djbdns*/*dnsmasq*/*none*), selected per phase via a
    *phase:backend* syntax in **VPN_SWITCH_PHASES_CONNECT** /
    **VPN_SWITCH_PHASES_DISCONNECT**. Custom backends can be added from a
    template. See **vpn-switch help phases**.

**Profile**
:   The list of variables a database carries, installed by **bootstrap** and
    brought up to date by **environment init**. *minimal* holds the
    interpreters, the settings and the pins of the commands that display or
    keep books; *all* holds every shipped variable, among them the pins that
    let the commands which change the database act when typed. See
    **vpn-switch help profile**.

## Command syntax

The canonical form is **vpn-switch** *\<object\>* *\<verb\>* [*args*],
where *object* is **wireguard**, **openvpn**, **session**, **logs**,
**phases**, **environment**, **profile**, **database**, etc.:

    vpn-switch wireguard import ~/server.conf
    vpn-switch session save work
    vpn-switch logs clean

A small set of top-level *\<verb\>*-only shortcuts is provided for the most
common operations. Each delegates to one or more object-verb forms:

    vpn-switch start <config>     ->  wireguard start | openvpn start
    vpn-switch stop               ->  wireguard stop + openvpn stop (batch)
    vpn-switch sync               ->  database init + phases sync + environment init + version sync
    vpn-switch validate           ->  all <object> validate (batch)
    vpn-switch inspect            ->  all <object> inspect (batch)

Use the shortcut when the *object* is obvious or you want the bundled
behaviour; use the explicit *object verb* form when you need protocol- or
subsystem-specific control.
