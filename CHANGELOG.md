# Changelog

All notable changes to vpn-switch are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/), and the project aims to follow
[Semantic Versioning](https://semver.org/).

## [Unreleased] — towards 1.0.0

- The previews `wireguard patch <config>` and `openvpn patch <config>` show
  `PrivateKey`, `PresharedKey` and the inline blocks that hold a secret (`key`,
  `tls-auth`, `tls-crypt`, `tls-crypt-v2`, `secret`, `pkcs12`,
  `auth-user-pass`, `http-proxy-user-pass`, `askpass`) as `<redacted>`: what a
  command prints is kept in its trace. The session patch writes from file to
  file and is unchanged.
- One program, one variable: `VPN_SWITCH_BINARY_<name>`. `VPN_SWITCH_PFCTL`,
  `VPN_SWITCH_WG` and `VPN_SWITCH_INSTALL` are now `VPN_SWITCH_BINARY_pfctl`,
  `VPN_SWITCH_BINARY_wg` and `VPN_SWITCH_BINARY_install`; the resolvconf
  helpers are `VPN_SWITCH_BINARY_{wg,ovpn}_resolvconf_{up,down}` (they replace
  `VPN_SWITCH_RESOLVCONF_<protocol>`); `VPN_SWITCH_OPENVPN` is gone
  (`VPN_SWITCH_BINARY_openvpn` was the one in force). The phases call every
  program through its variable: `wg show` and the helpers under
  `/usr/local/sbin` were fixed in the phase scripts. The firewall phase loads
  `VPN_SWITCH_PF_CONF` (it loaded `/etc/pf.conf` whatever the variable said).
  `binaries validate` looks for the programs in `VPN_SWITCH_PATH`, where the
  generated scripts find them. After the upgrade, once: `vpn-switch sync |
  sh` (the variables of the profile and the phase scripts of the database);
  a value set under an old name is set again under the new one.
- `VPN_SWITCH_PREFIX` is the installation prefix, written by the installer;
  `VPN_SWITCH_LIBDIR` is derived from it. `gmake install PREFIX=<other>` now
  yields a working installation: the helpers are found under `<other>/sbin`.

- Help, as in the sister tools. `help env [<name> [<location>]]` and
  `help intp <function> [<location>]` replace `helpenv` and `helpintp`;
  `help env` alone lists the documented variables. `environment init
  [<profile>]` replaces `env sync`: it installs the variables of one
  profile into `.env/default` (without a name the database's own, which
  `profile show` names), removes a default the profile no longer lists,
  and is a line of `sync`. The topics `help environment`, `help profile`
  and `help phases` are files under `template/manual/`. The manual is
  generated: `help manual` writes it from `template/manual/`, the help
  blocks and the `# @summary` line of each setting, and `gmake manpage`
  renders it. The checks of `validate` (`install validate`, `database
  validate`, ...), `list`, `link`, `remove` and `phases lift` are
  described commands; a command names the settings it reads. After an
  upgrade of an existing database, once: `vpn-switch environment init
  <profile> | sh`, with the profile the database was made with.
- Variables are never implicit. No line reads a variable with a fallback
  (`${NAME:-value}` and its three siblings are gone from program, templates,
  service scripts and suites; an architecture rule holds every tracked file
  against them). An unset variable stops the run and names itself. The
  context a call hands to its children is built once (`context_enter`) and
  handed on whole; a database that lacks a variable of its profile stops the
  call (`vpn-switch environment init` brings it to the template); every platform
  variable is checked once the platform file is read. A comment or blank
  first line in an `.env` file is the empty value, no longer "unset";
  `optional_get_or_else <NAME> <default>` is the one access with a default,
  for an empty variable only. The profile minimal gains
  `VPN_SWITCH_USER_openvpn`, `VPN_SWITCH_GROUP_openvpn` and
  `VPN_SWITCH_DNS_UPDOWN_openvpn` (the OpenVPN patch reads them). Bootstrap
  runs in one complete environment (the template's) instead of three
  hand-written partial ones. FreeBSD rc.d declares its variables with
  `set_rcvar`; the resolvconf hooks refuse a call without an interface.
  After an upgrade: `vpn-switch environment init`.
- Firewall connect phase: the two table files are
  `VPN_SWITCH_VPN_DNS_TABLE` and `VPN_SWITCH_VPN_REMOTES_TABLE` (new), no
  longer fixed paths; `VPN_SWITCH_PROTON_REMOTES_TABLE`, which nothing
  read, is gone. A session without a disconnect script (made before the
  phases) is refused with the way to create it again; the legacy
  teardown with its built-in defaults is gone.
- `status` names the session that owns the interface: a line `Session:`
  with its PID, its saved names, its config and its start, as `session
  list` shows them.
- `printenv` takes no argument, and its help says so; one variable with
  its source is `getenv <VAR>`.
- FreeBSD: the package carries nothing of a machine. The devd rule names no
  interface (`service vpn_switch linkup <interface>`, the service acts only
  for `vpn_switch_ifname`); `gmake install` no longer writes
  `etc/rc.conf.d/vpn_switch` -- user, database and uplink are set with
  `sysrc -f`. An existing file is left alone.
- Firewall connect phase: a file that cannot be written fails the phase
  before pf is reloaded (it used to report success); pfctl's message is
  shown; the macro file is `VPN_SWITCH_INTERFACES_MACRO`; the phase
  templates read their variables without a fallback.
- docs/TUTORIAL_BIG_PICTURE.md: the page before all others for someone
  new to a VPN with a kill switch. The way back first, the six states of
  a machine, the firewall planned in words, a practice database, one
  piece at a time, and the loop of `inspect`, going back and asking;
  per system a pointer to its own manual. The quickstart, the firewall
  and the inspect tutorial point at it.
- The firewall tutorial and its picture use invented example networks.
- New connect phase `handshake` (WireGuard and OpenVPN): `start` used to
  succeed when `wg-quick up` or the OpenVPN daemon did, whether or not the
  peer answered. With `VPN_SWITCH_PHASES_CONNECT "firewall vpn handshake
  dns"` the phase waits `VPN_SWITCH_HANDSHAKE_TIMEOUT` seconds (default 20)
  for the first WireGuard handshake, or for the address on OpenVPN's tunnel
  device; without it the session's disconnect script runs and `start`
  fails. Not in the default list yet.
- `pf.conf.example` beside the pf backend's starter files
  (`template/phase/base/firewall/pf/`): a default-block ruleset for a
  workstation, with the tables and the macro file the firewall phase
  fills; TUTORIAL_FIREWALL.md shows how to install and adapt it,
  TUTORIAL_INSPECT.md how to find a fault from `validate` and `inspect`
  output together with an assistant. SECURITY.md states the trust
  assumptions.
- A WireGuard file's command lines no longer run: `wg-quick` executes
  `PreUp`/`PostUp`/`PreDown`/`PostDown` as root, and until now the patch
  took out only the ones that call resolvconf. The new variable
  `VPN_SWITCH_HOOKS_wireguard` (`strip`, the default, or `keep`) takes
  every such line out of the session copy and names it on stderr. **A
  database that relied on a provider file's PostUp line sets `keep`.**
- The same for OpenVPN: `VPN_SWITCH_HOOKS_openvpn` (`strip`, the default,
  or `keep`) takes `route-up`, `tls-verify`, `plugin`, `script-security`
  and the other directives that start a command out of the session copy
  and names them on stderr; `up` and `down` go in either case, as before.
  **A database whose OpenVPN file needs such a directive sets `keep`.**
- OpenVPN patch: one program (`template/awk/openvpn-patch.awk`) for
  `openvpn patch <config>` and for the session; there were two. Fixed with
  it: the session copy never got the credentials file
  (`VPN_SWITCH_CREDENTIALS_openvpn` reached only the preview, so a bare
  `auth-user-pass` prompted in a daemon), an existing `dev` line stayed
  beside the appended one, and the preview named another PID file than
  the session.
- Dual-stack WireGuard files on a host without IPv6: the new variable
  `VPN_SWITCH_IPV6_wireguard` (`keep`, the default, or `strip`) says what
  the patch does with the IPv6 elements of `Address` and `DNS`. `strip`
  takes them out of the session copy, names each one on stderr, drops a
  DNS line left empty and refuses a file whose only address is IPv6;
  `AllowedIPs` is never changed. The imported file stays the provider's, so
  the choice can change without a new import. The preview (`wireguard
  patch`) and the session patch of `start` are one program now
  (`template/awk/wireguard-patch.awk`). Databases from before the variable
  need `vpn-switch environment init` once.
- The credentials file of OpenVPN documented end to end: the pin
  `VPN_SWITCH_CREDENTIALS_openvpn` in the manual's ENVIRONMENT and EXAMPLES,
  `@env` on `openvpn start` and `openvpn patch`, and a tutorial
  (TUTORIAL_OPENVPN.md): the two-line file outside the database, what a
  session keeps (the path), rotation when the provider reissues the VPN
  credentials, and that no export carries the file.
- `import` into a database that is not there makes it: the dump names its
  profile (new header line `# Profile:`), its signature is verified against
  the keyring the dump's own `openpgp add` record names (an absolute
  gnupghome that exists here, else the user's default keyring), the
  database is bootstrapped with that profile, the signer pinned under the
  record name the dump carries, the terminal interpreter pinned to `sh`
  (an import is asked for), then the import runs as always (`import
  bootstrap`, internal; `import` joins the commands that run without a
  database). The patch script `template/rescue/vpn-switch-import-db-patch.sh`
  (with the template tree under `lib/vpn-switch/template/rescue/`) builds
  a user's database into a rescue root for elebake's `stage rescue patch`:
  `sh <script> <user> <resources>`, as root inside the root (elebake puts a
  one-shot jail on it), `su -l` to the user: the signer's public key from
  `signer.asc` into the user's keyring, then `vpn-switch import`.
- The session block of a dump says what a saved session IS, in the user's
  own words: `<protocol> start <config>` then `session save <name>` (one
  start, one save per name), inside a guard that binds the connect
  terminals to `cat` -- the replay builds each session with its scripts
  and connects nothing -- and switches the environment cache back on after
  each pin change. The block of internal steps with the `"$$"` placeholder
  (`session create`/`populate`, `patch`, `configure`) is gone: it replayed
  the inner form of a session instead of describing one, and carried only
  the first. `sync` starts with `database init`, so a database older than
  the source gains the directories the pair needs (`export/`, `openpgp/`,
  `provenance/`); the pair's files are the owner's alone (dump, signature
  and bundle 0600). The root above the database (`VPN_SWITCH_ROOT`) now
  survives the re-exec and the batch environment.

- The export/import pair, ported from elebake: `export redacted|full|minimized <dump> <bundle>`
  writes the database as a dump plus a bundle of the files it names
  (configurations, openpgp records, receipts -- the strategy says which travel: redacted leaves the credentials at home, minimized the receipts), the bundle's MANIFEST
  attested and the dump sealed to the bundle and signed with the pinned
  OpenPGP key (`openpgp add`, `VPN_SWITCH_ARCHIVE_ATTEST_KEY`); `import
  <dump> <bundle>` verifies signer, seal and MANIFEST before anything
  lands, files a receipt (`provenance list`) and refuses a downgrade by
  serial. `restore` takes the same admissibility path, so an unsigned dump
  no longer replays. Dumps carry `# Version: 1` and `# Serial:`; their
  import lines name files against `"$VPN_SWITCH_ARCHIVE_BASE"`, which a
  plain restore binds to the database and an import to the extracted
  bundle. The dispatcher binds the longest anchor name first (`filter
  full a b` is `filter_full`/2, not `filter`/3) and the metadata
  generator keeps names with inner digits (`restore_v1`).

- FreeBSD rc.d: the devd `linkup` does nothing until the boot's own `start`
  has run (`/var/run/vpn_switch.started`): the uplink's LINK_UP is queued
  before devd runs, so `linkup` used to start the session before pf and the
  routes ("Firewall configuration failed") and `start` then ran it again
  (illyria 2026-09-18). Two starts at once (a flapping uplink) are
  serialized by the lock directory `/var/run/vpn_switch.lock`; the loser
  prints one line and returns 0.

The first public release. vpn-switch was developed privately from 2024 to 2026;
rather than replay that history commit by commit, this entry summarises the
capabilities present at 1.0.

### Added

**Boot integration (FreeBSD)**

- The rc.d service `vpn_switch` now does what its name promises: it brings
  the saved default session up at boot, ordered before `ntpdate`/`ntpd`/
  `openntpd` (a firewall that only lets the tunnel out leaves the time
  daemons without DNS until the VPN egress exists), after waiting for the
  uplink to have link and an address. A devd rule (`etc/devd/vpn_switch.conf`)
  calls `service vpn_switch linkup` whenever the uplink reports `LINK_UP`;
  both paths are no-ops while a session is connected.
- The service runs vpn-switch as the database owner. `gmake install`
  derives user, database (`~/.vpn-switch/db`) and uplink (default `lagg0`)
  from `SUDO_USER` and writes them to `etc/rc.conf.d/vpn_switch` once;
  `VPN_SWITCH_RC_USER` / `VPN_SWITCH_RC_IFNAME` override at install time.
  The previous placeholder script (credentials.txt under /data/vpn, a start
  that only ran `status`) is gone.

**Shell completion**

- `vpn-switch complete <words...>` prints completion candidates for a
  partially typed command line, derived from the `#@help` corpus: command
  words from the `@command` usages, placeholder values (configs, categories,
  sessions, variables, phases, profiles) from the database. New corpus tags
  `@defcompletion <placeholder> <source>` (one table in `include/help.sh`) and
  `@completion <placeholder> <source>` (per-command override); architecture
  test C fails if a usage placeholder has no source.
- `completion/vpn-switch.bash`: the bash side, a thin loop over that output,
  installed to `share/bash-completion/completions/vpn-switch` by `gmake
  install`. Existing databases pick up the display pin with `vpn-switch
  environment init`.
- Usage lines `help env [<name> [<location>]]` and `help intp <function>
  [<location>]` write the layer placeholder in angle brackets like every
  other one.

**Protocols & connection**

- WireGuard and OpenVPN support behind a shared command surface.
- Protocol-agnostic `start` / `stop` / `status`. `start` auto-detects the
  protocol and, with no argument, resumes the default session or picks one at
  random.
- Patched WireGuard configs get `PersistentKeepalive` injected when the
  provider config sets none, so tunnels survive NAT rebinds and link flaps
  instead of staying silent until rebuilt by hand. Default 25 s, configurable
  via `VPN_SWITCH_KEEPALIVE_wireguard` (`0` disables, an explicit value in the
  config always wins).

**Configuration database**

- Filesystem-based config database with per-protocol `import`, `list`, `add`,
  `link`, `remove`, `validate`, `clean`, `info`, `patch`, and `dump`.
- Categories / groups and symlink aliases to organise many configurations.

**Sessions**

- Session caching: each connect writes a replayable `connect.sh` for instant
  reconnects.
- Named sessions — `session save` / `start` / `stop` / `show` / `list` /
  `remove` / `clean` — plus `session refresh` to reconcile interface ownership
  against the peers actually loaded.

**Database lifecycle**

- `bootstrap` / `init` with selectable profiles (minimal / all / custom).
- `dump` / `restore` / `batch` for portable backup and migration.
- `sync` (phases + env + version) and `version` drift detection against the
  installed source templates.

**Environment & customisation**

- Two-tier environment (`.env/default` + `.env/local`) via `setenv` / `getenv`
  / `unsetenv` / `printenv`, plus `environment cache` / `environment inspect`.
- Phase-based connect/disconnect scripts with a lifting engine and backend
  selection (firewall: pf / ipfw / iptables; DNS: resolvconf / unbound / …).
- Per-function interpreters — execute, display (dry-run), log, or replace any
  step by setting one variable.

**Diagnostics**

- `validate` with 12 sub-checks (each also runnable on its own), `inspect` for
  a full descriptive state dump, and `logs validate` / `logs clean`.

**Help & documentation**

- Generated help system: `vpn-switch help`, per-group and per-command help,
  rendered from in-source doc-blocks. The `vpn-switch(1)` man page COMMANDS
  section is generated from the same corpus, so help and the man page cannot
  drift apart.
- Install guide, quick-start / sessions / migration / troubleshooting tutorials,
  and architecture / design documentation.

**Platform & packaging**

- Pure POSIX `/bin/sh` — no language runtime, daemon, or third-party
  dependencies.
- Cross-platform install (FreeBSD rc.d service + Linux systemd unit template),
  FHS-compliant layout, and a `GNUmakefile` for build / install / test.

### Tested

- 1736 tests / 4734 assertions, green on FreeBSD and Debian, across unit,
  integration, and architecture suites.

[Unreleased]: https://github.com/enk-ode/vpn-switch
