% VPN-SWITCH(1) vpn-switch | General Commands Manual
% Dr. Johannes Brügmann
% December 12, 2026

# NAME

vpn-switch - POSIX-shell VPN connection manager for FreeBSD and Linux

# SYNOPSIS

**vpn-switch** *command* [*arguments*]

**vpn-switch help** [*command* | *group* | *topic*]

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

# COMMANDS

Every command, grouped as `vpn-switch help` groups it. `vpn-switch help <command>` shows parameters, environment and examples.

## Without a database

The only commands that run without an existing database. Start here on a
fresh install.

**bootstrap \<path\> [\<profile\>]**
:   Create a new database at \<path\> with the named profile; without a profile it is minimal

**help [\<command\>]**
:   Show the grouped overview, or detail for a command, a group or a topic

**help environment**
:   The concept topic: the environment system and the safety-first design (interpreters, pins, where a variable lives, profiles, unset and empty variables) -- template/manual/topic-environment.md

**help profile**
:   The concept topic: what a profile is, the shipped profiles, how a database gets and keeps one -- template/manual/topic-profile.md

**help phases**
:   The concept topic: the patch step and the ordered phases of connect and disconnect (firewall, vpn, dns), their backends -- template/manual/topic-phases.md

**help manual**
:   Emit the complete manual as Pandoc Markdown, part by part: the title block, the prose building blocks from template/manual/, COMMANDS from the help corpus, ENVIRONMENT from the variable templates -- one truth per content kind (gmake manpage renders docs/vpn-switch.1 from it)

**help manual title**
:   The Pandoc title block of the manual: name, section, author, today's date

**help manual commands**
:   The COMMANDS section of the manual, generated from the help corpus and grouped as 'vpn-switch help' groups it

**help manual environment**
:   The ENVIRONMENT section of the manual: one entry per shipped setting, its @summary as the body -- the templates ARE the corpus (help env reads the same files); profiles and interpreter pins are not listed

**complete [\<words\>]**
:   Print completion candidates for a partially typed command line (bash-completion back-end)

## Connection

Bring tunnels up and down.

**stop**
:   Stop every active VPN session (idempotent)

**start [\<config\>]**
:   Connect using a config; with no argument, resume the default session or pick at random

## Sessions

A session is one started VPN instance: a process plus its .session/\<PID\>/
metadata. Save, resume, inspect and reconcile them.

**session disconnect \<PID\>**
:   Lower-level disconnect of a session by PID (no name resolution)

**session stop [\<name\>\|\<PID\>]**
:   Stop an active session; with no argument, stop all active sessions

**session list**
:   Show all active and saved sessions

**session show [\<name\>\|\<PID\>]**
:   Show a session's cached connect script and metadata

**session remove \<name\>\|\<PID\>**
:   Remove a stopped session from the database

**session start [\<name\>\|\<PID\>]**
:   Resume a saved session by replaying its cached connect script

**session switch \<name\>\|\<PID\> [\<from\>]**
:   Stop active sessions (all, or only \<from\>), then resume the target session

**session save [\<name\>]**
:   Save the most-recent session (the link 'latest') under a name for later resumption. Without a name the name is default, and that one carries weight: the rc.d service starts the default session at boot and restores it when the connection drops

**session clean**
:   Remove stale session symlinks and orphaned sessions

**session refresh**
:   Reconcile interface ownership with the loaded peers

**session help**
:   Show session-management command help

**Reserved Session Keywords**
:   
    latest   - system-managed ownership pointer, updated on each start
    default  - user-managed, set via 'session save' with no name

## WireGuard

Manage WireGuard configurations, categories and tunnels.

**wireguard start [\<category\>]**
:   Start a WireGuard tunnel; with no argument, use the default or a random config

**wireguard stop [\<interface\>]**
:   Stop WireGuard sessions, or one specific interface

**wireguard import \<file\>**
:   Import a WireGuard .conf file into the database

**wireguard list [\<category\>]**
:   List WireGuard configs and categories

**wireguard add \<category\> [\<config\> [\<alias\>]]**
:   Create a category, or link a config into one

**wireguard link \<alias\> \<target\>**
:   Create a protocol-level alias to a config

**wireguard remove \<name\>**
:   Remove a config, link or category (with safety checks)

**wireguard validate**
:   Check WireGuard symlink integrity in the database

**wireguard clean [\<category\>]**
:   Generate cleanup commands for broken links

**wireguard patch \<config\>**
:   Preview the patched config that would be used to connect

**wireguard info \<category\>**
:   Show category details, including config expiry dates

**wireguard dump**
:   Generate restorable shell commands for all WireGuard configs

**wireguard help**
:   Show WireGuard command help

## OpenVPN

Manage OpenVPN configurations, groups and tunnels.

**openvpn start [\<group\>]**
:   Start an OpenVPN tunnel; with no argument, use the default or a random config

**openvpn stop [\<interface\>]**
:   Stop OpenVPN sessions, or one specific interface

**openvpn patch \<config\>**
:   Preview the patched config that would be used to connect

**openvpn import \<path\>**
:   Import an OpenVPN .ovpn file into the database

**openvpn list [\<group\>]**
:   List OpenVPN configs and groups

**openvpn add \<group\> [\<config\> [\<alias\>]]**
:   Create a group, or link a config into one

**openvpn link \<alias\> \<target\>**
:   Create a protocol-level alias to a config

**openvpn remove \<name\>**
:   Remove a config or link (with safety checks)

**openvpn validate**
:   Check OpenVPN symlink integrity in the database

**openvpn clean**
:   Generate cleanup commands for broken links

**openvpn info \<group\>**
:   Show group details and configurations

**openvpn dump**
:   Generate restorable shell commands for all OpenVPN configs

**openvpn help**
:   Show OpenVPN command help

## Database lifecycle

Back up, restore and refresh the database itself (sync brings it to the
installed source); export and import the signed pair (dump + bundle) that
moves it to another machine.

**export \<strategy\> \<dump\> \<bundle\>**
:   Write the two artifacts that travel apart, bound and signed: the DUMP to a path of your choosing (commit it), the BUNDLE to its store. The strategy is the first word: redacted (no credentials, for sending) \| full (own machines, disaster recovery) \| minimized (rescue: the configurations and the key, no receipts). Every strategy describes the database completely and governs the payload only

**restore \<dump\> [\<base\>]**
:   Replay a dump into the current database -- only a dump signed by the PINNED attest key, at or above the lineage's serial; \<base\> binds where its base elements come from (default: this database). The dump's format (its '# Version:' header) selects the restore that speaks it: 'restore v\<format\> \<dump\> \<base\>', which reads the serial, the pinned key, the signer and the signer's floor once and hands them down -- into a database that does not yet hold the records (an identical import is refused as 'already exists', the rest replays)

**filter \<collection\> \<filtered\>**
:   Apply the default strategy to a collection (delegates: default -\> redacted)

**filter redacted \<collection\> \<filtered\>**
:   Drop what is a secret: the VPN configurations themselves (wireguard/*.conf, openvpn/*.ovpn carry keys and credentials) -- and always the operational directories. The description still travels complete (categories, links, sessions, keys, receipts); what a bug report or a second machine's skeleton needs, without the credentials. The collection is readable: rewrite to 'filter write redacted ...', else an error line

**filter full \<collection\> \<filtered\>**
:   Keep everything except the operational directories: the configurations with their keys travel. For one's own machines (a rescue medium, a second host), never for sending to strangers. The collection is readable: rewrite to 'filter write full ...', else an error line

**filter minimized \<collection\> \<filtered\>**
:   Keep what connecting needs only: the configurations (wireguard/, openvpn/) and the attest key; no receipts. What a rescue system needs to come online, nothing of the lineage. The collection is readable: rewrite to 'filter write minimized ...', else an error line

**bundle \<collection\> \<archive\>**
:   Pack the collected files with VPN_SWITCH_ARCHIVER: the collection is readable, the archiver set, the archive path absolute, the manifest pair (MANIFEST + MANIFEST.asc) lies beside the collection -- an archive that carries no tamper detection is not an artifact this tool produces -- and the collection lives inside the database (the pair is packed by its database-relative path); then 'bundle pack'

**seal \<dump\> \<bundle\>**
:   Append the bundle's sha256 and size to the dump as its seal line ('# Bundle: sha256=... bytes=...'): both files readable, the dump not yet sealed (a dump names ONE bundle) and not yet attested (sealing after signing would invalidate the signature); then 'seal write'. Attest the dump AFTER sealing so one signature covers both

**seal verify \<dump\> \<bundle\>**
:   Check that the dump's seal line names THIS bundle (sha256 and size): both files readable, the dump sealed, the seal matching -- a mismatch fails the command before anything is extracted

**incoming clear \<directory\>**
:   Empty one scratch directory under $VPN_SWITCH_ROOT/incoming/ -- import's own unpacking area, cleared before each extract so a re-import never trips over the last one, and after the restore so the unpacked configurations do not stay behind. The path lies below incoming/ and carries no '..': rewrite to 'incoming remove', else an error line (only import's own scratch is cleared here, never a database)

**extract \<archive\> \<destination\>**
:   Unpack an archive into a scratch directory with VPN_SWITCH_EXTRACTOR: the archive readable, the extractor set, the destination absolute and empty (or not yet there); then 'extract unpack'

**import \<dump\> \<bundle\>**
:   Replay an exported pair into the current database, checked end to end BEFORE anything lands, cheapest first, every detail read ONCE on the way in and handed down: the dump's serial, the pinned signer, the dump's signature (gpg once), the signer's floor, this database's serial; then 'import \<dump\> \<bundle\> \<serial\> \<key\> \<fpr\> \<floor\> \<cur\>' -- the seal (this bundle is the one the dump names), the bundle unpacked into import's own scratch under incoming/, its MANIFEST (pinned signer, every hash), the receipt filed BEFORE the replay (the replay runs keep-going, so a redacted pair's withheld elements cost no receipt), the replay. ONLY into an EMPTY database (a fresh bootstrap with the attest key pinned): on a database that already holds the configs the replay reports them as existing and goes on

**import bootstrap \<dump\> \<bundle\>**
:   Import into a database that is not there (no .env layer under VPN_SWITCH_BASE): the dump is readable and signed, names its profile ('# Profile:' in its header) and carries the openpgp record of its signer ('openpgp add \<name\> \<keyid\> [\<gnupghome\>]'); the signature is verified against the keyring that record names -- an absolute gnupghome that exists here, else YOUR default keyring (a gnupghome inside the database travels in the bundle and serves after the import, not before); then 'import bootstrap \<dump\> \<bundle\> \<profile\> \<record\> \<fingerprint\> [\<gnupghome\>]'. The trust is the keyring's: the first signer a fresh database meets is one whose public key you hold

**attest \<file\> \<key\>**
:   Sign a file with a registered openpgp key (armored detached signature -\> \<file\>.asc): the file exists, the record exists and carries its keyid; then 'attest sign'

**attest verify \<file\> \<key\>**
:   Check a detached signature at generation time -- signed by the PINNED key, key neither expired nor revoked: the file exists, the record exists and is complete; then 'attest signer pinned' (a finding fails the command)

**phases lift \<phase\>**
:   Generate one phase script of the database from one backend template: \<phase\> is written phase:backend (firewall:pf); template/phase/\<profile\>/\<phase\>/\<backend\>.sh, a plain list of shell lines, becomes .include/phase/\<profile\>/\<phase\>/\<backend\>.sh with its verify, prepare, execute and inspect parts -- rewrite to 'lift \<phase\> \<template\> \<script\>', else an error line. 'phases sync' runs it for every backend

**dump**
:   Export the database as an executable shell script: the export serial read here, then 'dump \<serial\>' -- the header (version, date, serial), the environment prologue, the keys, every protocol, the sessions, the receipts, the environment epilogue. Import lines reference base elements against "$VPN_SWITCH_ARCHIVE_BASE"; 'export' pairs the dump with the bundle that carries them

**batch [\<file\>]**
:   Execute vpn-switch commands line by line, from a file or, without one, from stdin ('vpn-switch dump \| vpn-switch batch')

**sync**
:   Refresh the database from the installed source templates: the layout (database init), the phases (phases sync), the defaults of the database's profile (environment init), the version stamp (version sync). Overrides in .env/local stay

**version sync**
:   Stamp the database's .version with the source's current SHA

**version**
:   Report the database and source SHAs (drift means run 'sync')

**link \<alias\> \<protocol\>**
:   Give a protocol directory of the database a second name: the symlink \<alias\> -\> \<protocol\> at the top of the database; an alias that already exists is an error

**remove \<alias\>**
:   Remove a name 'link' gave to a protocol directory: the symlink \<alias\> at the top of the database; anything that is not a symlink is refused

**manifest \<collection\> \<manifest\>**
:   Hash every entry of a collection into a manifest, (LC_ALL=C-sorted 'path sha256=hash', symlinks as 'path symlink=target'): the collection is readable, the manifest is named MANIFEST (import looks for it by name, next to the collection), every entry is hashable; then 'manifest write' -- everything hashed at generation, the emission is one concrete heredoc write

**manifest attest \<collection\> \<key\>**
:   Write the manifest for a collection and sign it, side by side with the collection: manifest + attest

**manifest verify \<manifest\> \<base\> \<key\>**
:   Verify a manifest, both judgments at generation time: the signature (attest verify: signed by the PINNED key, key neither expired nor revoked) and the tree (manifest match: every listed entry present and identical) -- a finding fails the batch before restore replays anything. The key is the RECEIVER's openpgp record naming the signer it expects

**manifest match \<manifest\> \<base\>**
:   Does the tree under \<base\> match the manifest? The manifest is readable and lists entries, the base exists; then 'manifest tree matches' -- every listed file hashes identically, every listed symlink points where recorded (MISSING, CHANGED, RETARGETED fail). Files present but unlisted are not findings: the base is an extraction directory

**phases sync [\<phase\>]**
:   Refresh phase scripts (firewall, vpn, dns) from source templates

**provenance serial**
:   Advance the export serial by one: the number read here, then 'provenance serial \<current\>' -- export does this LAST, once the pair is attested: the dump header already carries current+1, so a failed export leaves the number to the next attempt (serials were once lost to a pinentry that could not open)

**provenance add \<dump\> \<bundle\>**
:   File the receipt of an admitted import. Every detail read ONCE on the way in and handed down -- the dump's serial, the pinned key, the signer (gpg once), the signer's floor, this database's serial -- then 'provenance add \<dump\> \<bundle\> \<serial\> \<key\> \<fpr\> \<floor\> \<cur\>': the bundle readable or '-', the serial not a downgrade, 'provenance receipt' (files it, or says it is filed, or refuses a differing one) and the export serial raised to the imported one

**provenance import \<id\> \<absfile\>**
:   Copy ONE file of a receipt record from another database (dump/restore base element; the record directory is created on first file): the id is a record name, the source exists; then 'provenance import place'

**provenance dump**
:   Emit the provenance portion of a database dump: one 'provenance import' line per receipt file (cat-pinned: dump TEXT, replayed by restore); none is a comment line

**provenance collect**
:   Text terminal: the receipt record files that belong into an archive, by their real path against "$VPN_SWITCH_ARCHIVE_BASE"

**provenance list**
:   The export serial and every receipt: the serial read here, then 'provenance list \<serial\>' renders

## Keys

The attest key: an openpgp record names the GnuPG key that signs what
this database exports and the signer a receiver expects (pinned).

**openpgp add \<name\> \<keyid\> [\<gnupghome\>]**
:   Register a GnuPG attest key; gnupghome for a keyring living elsewhere: the name is a record name, the keyid is hex; then 'openpgp record'

**openpgp dump**
:   Emit the openpgp portion of a database dump: one 'openpgp add' replay line per registered key, in the arity of the record (cat-pinned: dump TEXT, replayed by 'restore'), plus one 'openpgp import' per extra file; none is a comment line

**openpgp import \<name\> \<absfile\>**
:   Copy ONE extra file into the key record -- dump/restore base element (the schema files travel as the 'openpgp add' replay): rewrite to 'key import openpgp \<name\> \<absfile\>'

**openpgp collect**
:   List the files of the openpgp key records that belong into an archive -- public material only; private key material stays a path promise into the world: one 'openpgp collect \<key\>' per record, none is a comment line

## Configuration

The database's environment: the profile installed and brought to the
template (environment init), the cache; variables and interpreter pins
read and changed (setenv, getenv, unsetenv, setintp, getintp), their
documentation (help env, help intp).

**environment init [\<profile\>]**
:   Install a profile's template variables into .env/default -- a line of init and of sync, and the step after an update of vpn-switch: a variable new in template/environment reaches a database only this way (the cache is dropped with it). Without an argument the profile is the database's own, read from .env/default/VPN_SWITCH_PROFILE_\<PROFILE\> (profile show): rewrite to 'environment init \<profile\>'; no profile installed, or more than one, is an error

**profile show**
:   The database's profile: the name from .env/default/VPN_SWITCH_PROFILE_\<PROFILE\>, how many variables that list names, how many of them .env/default holds, and how many the shipped list of the same profile names now -- a shipped count above the installed one says 'environment init' is due

**environment refresh**
:   The environment as a new call finds it: at generation time VPN_SWITCH_CACHE_ENV_ARGS and VPN_SWITCH_CONTEXT_BOOTSTRAPPED are emptied; the lines are 'environment cache off' and 'environment cache on' -- the cache rebuilt from .env/ when they run, the calls after them look their pins up afresh. A dump places it after the setenv lines of its prologue and of its epilogue

**environment cache [on\|off\|status]**
:   Manage the cached-environment optimisation

**setenv \<VAR\> \<value\>**
:   Set a vpn-switch environment variable (writes to .env/local/)

**getenv \<VAR\>**
:   Print the value of a variable (stdout) with its source (stderr): the database's override, else its default, else the template's line -- and that last one is no value in force: a variable outside the database's profile is read by no run, the source line says so

**unsetenv \<VAR\>**
:   Remove a variable from .env/local/

**printenv**
:   Show all effective environment variables, sorted; one variable with its source is 'getenv \<VAR\>'

**help env [\<name\> [\<location\>]]**
:   Text terminal: the documented variables (templates, and the copies under .env); show one with 'help env \<name\>' -- the name resolves literal, then VPN_SWITCH_\<name\>, then VPN_SWITCH_INTERPRETER_\<name\>

**environment inspect**
:   Show the environment of a run and the databases: the lines of 'printenv' and 'database enumerate'

**setintp \<function\> \<interpreter\>**
:   Pin a function's interpreter: rewrite to 'setenv VPN_SWITCH_INTERPRETER_\<function\> \<interpreter\>' -- sugar for the pin's name, nothing more; a class default is set with setenv by its own name

**getintp \<function\>**
:   Show a function's pinned interpreter: rewrite to 'getenv VPN_SWITCH_INTERPRETER_\<function\>'

**unsetintp \<function\>**
:   Drop a function's local interpreter pin: rewrite to 'unsetenv VPN_SWITCH_INTERPRETER_\<function\>'; the default of the profile applies again

**help intp \<function\> [\<location\>]**
:   Show the documentation of a function's interpreter pin, from the layer that holds it (read at generation time; a function without a pin shows as 'no value in location'): rewrite to 'help intp \<function\> \<location\>', which is 'help env VPN_SWITCH_INTERPRETER_\<function\> \<location\>'

## Diagnostics

Inspect current state and check health.

**list**
:   List the configurations of every protocol in the database: one '\<protocol\> list' per protocol directory (wireguard list, openvpn list)

**inspect**
:   Full descriptive state dump (sessions, configs, phases, system)

**openpgp prerequisites**
:   Act terminal: the runtime check of the GnuPG attest toolchain. No card requirement here: gpg is card-agnostic (a keyring stub routes to the card transparently), and a pure-keyring key needs no card at all

**status**
:   Show a brief status of the active VPN and its interfaces; the line Session names the session that owns the interface: its PID, its saved names, its config, its start

**logs validate**
:   Check for old log files beyond the retention period

**logs clean**
:   Generate rm commands for old logs (review, then pipe to sh)

**phases validate**
:   One check of 'validate': the phase scripts of the database -- the directory .include/phase and its default profile link are there, the scripts of every protocol are executable, no script reads an undefined variable

**database validate**
:   One check of 'validate': the database structure -- every directory of the layout is there, and the extension links conf and ovpn

**binaries validate**
:   One check of 'validate': the programs are found -- sh, cat, grep, sed in PATH; every VPN_SWITCH_BINARY_* program in VPN_SWITCH_PATH, where the generated scripts find it

**network validate**
:   One check of 'validate': the interfaces -- the external and the two VPN interfaces carry different names, the external one exists, no VPN interface is left over from an earlier session

**permissions validate**
:   One check of 'validate': the modes -- the database 0700, every directory of the layout as the layout says, the configs of the sessions 0640 or stricter, the phase scripts executable

**environment validate**
:   One check of 'validate': the configuration -- the database directory exists, the interface names and the phase lists are not empty, the script is executable, .env/default is there

**install validate**
:   One check of 'validate': the installation -- the library directory with include/ and template/, the platform link fits this system, template/VERSION, the resolvconf helper scripts under \<prefix\>/sbin

**version validate**
:   One check of 'validate': the version stamp of the database (.version) against the installed source (template/VERSION); a difference means 'sync' is due

**sudo validate**
:   One check of 'validate': when an interpreter pin uses sudo, 'sudo -n true' must succeed (sudo without a password); nothing to check otherwise

**validate**
:   Health check: run all sub-checks (each is a command of its own: install validate, database validate, ...); non-zero exit on critical issues

# ENVIRONMENT

`VPN_SWITCH_BASE` names the database (`$HOME/.vpn-switch/db` when the caller's shell does not set it); it is a variable of the caller, never a value of the database. Everything else is a setting: one file per variable, the value on its first line, layered as `.env/local` (override, written by `setenv`), `.env/default` (the installed profile) and the shipped templates. Interpreter pins `VPN_SWITCH_INTERPRETER_<function>` decide per function whether emitted shell is displayed or executed: arity-specific before arity-agnostic before the class default (`VPN_SWITCH_TERMINAL_INTERPRETER`, default `cat`); `vpn-switch help intp <function>` shows one. Every setting below answers `vpn-switch help env <VAR>`.

**PATH**
:   PATH of vpn-switch itself and of the interpreter of each function: where the tools called by bare name are found (sed, grep, stat, ifconfig, pfctl, wg)

**VPN_SWITCH_ARCHIVER**
:   The packing command of 'bundle': $a is the archive, $b the base directory, the file list arrives on stdin

**VPN_SWITCH_ARCHIVE_ATTEST_KEY**
:   The openpgp record that signs what this database exports -- and the signer a receiver expects

**VPN_SWITCH_BATCH_COMBINATOR_INTERPRETER**
:   Interpreter of batch functions (three underscores): the lines go to a file under .tmp and 'batch' runs them one by one

**VPN_SWITCH_BINARY_install**
:   The install utility the connect script writes the firewall files with

**VPN_SWITCH_BINARY_openvpn**
:   Name of the OpenVPN program: how running sessions are recognised and what the vpn phase starts

**VPN_SWITCH_BINARY_ovpn_resolvconf_down**
:   The resolvconf helper script of OpenVPN for 'down' (ovpn-resolvconf-down), installed under \<prefix\>/sbin

**VPN_SWITCH_BINARY_ovpn_resolvconf_up**
:   The resolvconf helper script of OpenVPN for 'up' (ovpn-resolvconf-up), installed under \<prefix\>/sbin

**VPN_SWITCH_BINARY_pfctl**
:   The pf control utility: the firewall phase reloads the rules with it, validate and inspect look for it

**VPN_SWITCH_BINARY_wg**
:   The WireGuard control utility (wg): the handshake phase and inspect ask it for the state of the interface, validate looks for it

**VPN_SWITCH_BINARY_wg_resolvconf_down**
:   The resolvconf helper script of WireGuard for 'down' (wg-resolvconf-down), installed under \<prefix\>/sbin

**VPN_SWITCH_BINARY_wg_resolvconf_up**
:   The resolvconf helper script of WireGuard for 'up' (wg-resolvconf-up), installed under \<prefix\>/sbin

**VPN_SWITCH_BINARY_wireguard**
:   Name of the WireGuard program (wg-quick): how running sessions are recognised and what the vpn phase starts

**VPN_SWITCH_COMBINATOR_INTERPRETER**
:   Interpreter of combinator functions (two underscores): runs the one vpn-switch command the function wrote

**VPN_SWITCH_CREDENTIALS_openvpn**
:   Absolute path of a file with username and password (two lines, mode 0600, outside the database) that a bare auth-user-pass line is patched to name; empty: openvpn prompts

**VPN_SWITCH_DISPLAY_ANSI**
:   1 colours the output; any other value, the empty one included, is plain text

**VPN_SWITCH_DNS_UPDOWN_openvpn**
:   Value of the dns-updown directive in patched OpenVPN configs; empty: no directive is added

**VPN_SWITCH_DNS_openvpn**
:   DNS server of an OpenVPN session whose config names none

**VPN_SWITCH_DNS_wireguard**
:   DNS server of a WireGuard session whose config names none

**VPN_SWITCH_EXTRACTOR**
:   The unpacking command of 'extract': $a is the archive, $d the destination

**VPN_SWITCH_EXT_IF**
:   External network interface, written into the pf macros by the firewall phase

**VPN_SWITCH_GROUP_openvpn**
:   Group the patched OpenVPN config drops privileges to (the group directive); empty: the config's own directive stays

**VPN_SWITCH_HANDSHAKE_TIMEOUT**
:   Seconds the connect phase handshake waits for the peer's answer before it takes the connection down and fails

**VPN_SWITCH_HOOKS_openvpn**
:   What the patch does with the directives of an OpenVPN config that start a command: strip \| keep

**VPN_SWITCH_HOOKS_wireguard**
:   What the patch does with the PreUp, PostUp, PreDown and PostDown lines of a WireGuard config: strip \| keep

**VPN_SWITCH_INCLUDES**
:   Modules vpn-switch.sh preloads at startup, in this order (engine.sh is always loaded first, never lazy)

**VPN_SWITCH_INTERFACES_MACRO**
:   The pf macros file the firewall phase writes the interfaces to

**VPN_SWITCH_INTERFACE_openvpn**
:   Interface name of OpenVPN sessions

**VPN_SWITCH_INTERFACE_wireguard**
:   Interface name of WireGuard sessions

**VPN_SWITCH_IPV6_wireguard**
:   What the patch does with the IPv6 elements of Address and DNS in a WireGuard config: keep \| strip

**VPN_SWITCH_KEEPALIVE_wireguard**
:   PersistentKeepalive in seconds, put into a patched WireGuard config that sets none; 0: nothing is put in

**VPN_SWITCH_LIBDIR**
:   The directory of the program files (include/, template/): \<prefix\>/lib/vpn-switch when installed, beside the script in a checkout -- not a setting of a database

**VPN_SWITCH_PATH**
:   PATH of the generated connect and disconnect scripts: where every VPN_SWITCH_BINARY_* program is found; validate looks there too

**VPN_SWITCH_PF_CONF**
:   Path of the pf configuration the firewall phase loads (pfctl -f)

**VPN_SWITCH_PHASES_CONNECT**
:   The phases of connect, in order: phase[:backend][@profile] separated by blanks

**VPN_SWITCH_PHASES_DISCONNECT**
:   The phases of disconnect, in order: phase[:backend][@profile] separated by blanks

**VPN_SWITCH_PHASES_INSPECT**
:   The phases 'inspect' shows per protocol, in order

**VPN_SWITCH_PREFIX**
:   The installation prefix; written by the installer, empty in a checkout -- not a setting of a database

**VPN_SWITCH_PSEUDO_PROTOCOL**
:   Directories at the top of a database that are not VPN protocols (the commands that walk the protocols pass them over)

**VPN_SWITCH_RETENTION_DAYS_LOG**
:   Days the log files under .log/ are kept; 0 writes none

**VPN_SWITCH_RETENTION_DAYS_TRACE**
:   Days the trace files under .log/ are kept; 0 writes none

**VPN_SWITCH_SCRIPT_SHELL**
:   The shell of the generated connect and disconnect scripts (their first line)

**VPN_SWITCH_TERMINAL_INTERPRETER**
:   Interpreter of terminal functions without a pin (one underscore): cat shows their shell lines, sh runs them

**VPN_SWITCH_TRACE_FILE**
:   A trace file named by the caller's shell for one call; a variable of the caller, a file of this name in .env is passed over

**VPN_SWITCH_USER_openvpn**
:   User the patched OpenVPN config drops privileges to (the user directive); empty: the config's own directive stays

**VPN_SWITCH_VPN_DNS_TABLE**
:   The pf table file the firewall phase writes the DNS servers of the config to

**VPN_SWITCH_VPN_REMOTES_TABLE**
:   The pf table file the firewall phase writes the addresses of the VPN servers to

# FILES

**/usr/local/bin/vpn-switch**
:   The main script (location varies with install **PREFIX**).

**/usr/local/sbin/{wg,ovpn}-resolvconf-{up,down}**
:   DNS helper scripts (FreeBSD-specific; path hardcoded by phase scripts).

**/usr/local/lib/vpn-switch/include/\*.sh**
:   Shell module library (sourced at runtime via *VPN_SWITCH_LIBDIR*).

**/usr/local/lib/vpn-switch/template/**
:   Templates: environment defaults, phase scripts, platform variables,
    the texts of the manual, the *VERSION* marker.

**/usr/local/share/doc/vpn-switch/**
:   Installed documentation (*README.md*, *LICENSE*, *QUICK_REFERENCE.md*).

**$VPN_SWITCH_BASE/**
:   Per-user database (sessions, configurations, environment overrides, logs).
    Default: *$HOME/.vpn-switch/db*.

**$VPN_SWITCH_BASE/.env/default/**
:   What the profile installed (**bootstrap**, **environment init**).

**$VPN_SWITCH_BASE/.env/local/**
:   Per-user environment overrides. Highest priority. Edit via **setenv**
    rather than directly.

**$VPN_SWITCH_BASE/.session/\<PID\>/**
:   Active VPN session metadata (interface, protocol, original config,
    cached connect/disconnect scripts).

**$VPN_SWITCH_BASE/session/\<name\>**
:   Symlinks naming saved sessions for resumption.

**$VPN_SWITCH_BASE/.log/YYYY-MM-DD/**
:   Per-day log and trace files. Subject to retention via the
    *RETENTION_DAYS_** variables.

# EXIT STATUS

**0**
:   Success, no findings.

**70**
:   A variable the program reads is not set. The run stops before anything
    is assumed in its place and names the variable; for a database that
    lacks a setting of its profile, **vpn-switch environment init** installs
    it.

**non-zero**
:   For **validate**: critical findings detected (count of issues, capped).
    For other commands: command-specific failure.

# EXAMPLES

Bootstrap a per-user database and verify the install:

    vpn-switch bootstrap ~/.vpn-switch/db minimal
    vpn-switch validate

As shipped, a command that would change the system or the database shows
its shell lines instead of running them. To let the commands act when typed:

    vpn-switch setenv VPN_SWITCH_TERMINAL_INTERPRETER sh

Import a config, put it into a category, and connect to the category:

    vpn-switch wireguard import ~/Downloads/wg-CH-12.conf
    vpn-switch wireguard add privacy
    vpn-switch wireguard add privacy wg-CH-12.conf switzerland
    vpn-switch start privacy

Connect with OpenVPN to a provider that asks for a username and password:

    printf '%s\n' 'alice+pmp' 'the-vpn-password' > ~/.vpn-switch/credentials.txt
    chmod 0600 ~/.vpn-switch/credentials.txt
    vpn-switch setenv VPN_SWITCH_CREDENTIALS_openvpn ~/.vpn-switch/credentials.txt
    vpn-switch openvpn import ~/Downloads/provider-ch-12.ovpn
    vpn-switch openvpn patch provider-ch-12.ovpn     # auth-user-pass now names the file
    vpn-switch openvpn start provider-ch-12.ovpn

Save the live session by name, then resume later:

    vpn-switch session save work
    vpn-switch stop
    vpn-switch session start work

Inspect what a command would do, without executing:

    vpn-switch setintp start cat
    vpn-switch start privacy
    # Output: the next rewrite step ("$VPN_SWITCH_CONTEXT_SCRIPT" wireguard start privacy), not its result.
    vpn-switch unsetintp start

Read about a variable and about the pin of a function:

    vpn-switch help env EXT_IF
    vpn-switch help intp wireguard_list0

After upgrading vpn-switch, bring the database to the installed source:

    sudo gmake install
    vpn-switch sync
    vpn-switch version

# SEE ALSO

**INSTALL.md**(7), **TUTORIAL_QUICKSTART.md**(7),
**TUTORIAL_SESSIONS.md**(7), **TUTORIAL_OPENVPN.md**(7), **TUTORIAL_SUDO.md**(7),
**TUTORIAL_MIGRATION.md**(7), **TUTORIAL_TROUBLESHOOTING.md**(7),
**ARCHITECTURE.md**(7), **DEBUGGING_GUIDE.md**(7)

**wg-quick**(8), **openvpn**(8), **pf.conf**(5), **resolvconf**(8)

# REPOSITORY

Source, issues and releases: <https://github.com/enk-ode/vpn-switch>

# LICENSE

BSD 2-Clause License. See **LICENSE** in the source distribution.

# AUTHORS

Dr. Johannes Brügmann, with assistance from Claude (Anthropic), 2024–2026.

