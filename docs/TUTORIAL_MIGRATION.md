# vpn-switch - Migration & Backup Tutorial

## The short way: the signed pair (export / import)

Since the export/import pair exists, moving a database is two commands and
one decision. The decision is the attest key: an OpenPGP key that signs
what this database exports, registered as an `openpgp` record and pinned
in the environment. On the receiving side the SAME setting names the
record whose fingerprint an incoming dump must carry.

```sh
# the sender: register the key once, pin it, export
$ vpn-switch openpgp add attest 4E1F0A2B7C9D8E6F5A4B3C2D1E0F9A8B7C6D5E4F ~/.gnupg
$ vpn-switch setenv VPN_SWITCH_ARCHIVE_ATTEST_KEY attest
$ vpn-switch export full ~/backup/vpn-switch.sh ~/backup/vpn-switch.tar.gz
# ... attested MANIFEST, bundled 5 entries, seal, attested dump, serial 0 -> 1

# the receiver: a fresh database, the sender's key pinned, import
$ vpn-switch bootstrap ~/.vpn-switch/db minimal
$ vpn-switch openpgp add attest 4E1F0A2B7C9D8E6F5A4B3C2D1E0F9A8B7C6D5E4F
$ vpn-switch setenv VPN_SWITCH_ARCHIVE_ATTEST_KEY attest
$ vpn-switch import ~/backup/vpn-switch.sh ~/backup/vpn-switch.tar.gz
$ vpn-switch provenance list
# export serial: 1
# receipts (serial  restored  signer  dump  bundle  into  by)
#        1  2026-10-01T08:21:44Z  59B0A087EE180A91  edf61e96dde0  2ab1eb4261e3  db  user@host
```

The strategy comes first: `full` carries everything (your own machines), `redacted` leaves the configurations -- the credentials -- at home and ships the description (a bug report, a skeleton for a second machine), `minimized` carries the configurations and the key without the receipts (a rescue medium). What `export` writes: the **dump** (the database as a script of its own
commands, its import lines naming files against `"$VPN_SWITCH_ARCHIVE_BASE"`)
and the **bundle** (a tar of the files the dump names: `wireguard/*.conf`,
`openvpn/*.ovpn`, the openpgp records, the receipts), with an attested
`MANIFEST` inside. The dump's last line is the **seal** (`# Bundle:
sha256=... bytes=...`) binding it to that bundle; the signature `<dump>.asc`
covers dump and seal. What `import` checks before anything lands: the
pinned signer of the dump, the seal against the bundle it was given, the
MANIFEST against the extracted tree (every hash), and the serial against
the signer's last receipt (a downgrade is refused). Then it files the
receipt and replays the dump with the bundle as its base: no path
rewriting, no staging directory, the categories and links recreated by
the dump as before.

`restore <dump>` alone takes the same path (signer, serial) and binds the
base elements to the database itself: it serves a dump whose files are
already in place, never a dump from elsewhere. A dump without the
signature of the pinned key is refused since format 1 (`# Version: 1` in
the header); older dumps (no version header) must be exported again with
this vpn-switch.

The sections below describe the dump itself and the manual migration path
that predates the pair; they remain valid for reading a dump, and
superseded for moving one.

---

This tutorial covers `vpn-switch dump` / `vpn-switch restore` for backing
up a database and migrating between hosts. Every command was verified
against debian-host (Debian 12) and freebsd-host (FreeBSD 15.0) on 2026-05-21.

**Prerequisites:** Complete [TUTORIAL_QUICKSTART.md](TUTORIAL_QUICKSTART.md)
and have a working `$VPN_SWITCH_BASE` with at least one imported config.

---

## What `dump` Does (and Doesn't)

`vpn-switch dump` walks the active database and emits a portable shell
script that, when fed back through `vpn-switch restore`, recreates:

- `setenv` calls for the environment in `.env/local/` (a minimal profile
  subset in the prologue, the full set in the epilogue)
- `wireguard import` and `openvpn import` calls for every config
- Category and link structure for both protocols (`add` / `link` calls)
- Every saved session, as you create one yourself: `<protocol> start
  <config>` then `session save <name>`, inside a guard that binds the
  connect step to `cat` (the session is built, nothing connects)

What `dump` does **not** capture:

- The actual VPN process state (sessions in `active` state are dumped as
  metadata only — there's no live process to restore).
- The original config files. The dump references them by **absolute
  source path** (e.g.
  `/home/user/.vpn-switch/db/wireguard/wg-CH-12.conf`). For migration to a
  different host or path, you must transfer the config files separately
  and either keep the paths identical or rewrite them (see
  [Cross-host migration](#step-3-cross-host-migration-with-path-rewriting)
  below).
- Log files, trace files, batch-exit records (`.log/`, `.tmp/`).

The dump output is a regular shell script — read it before running it.

---

## Step 1: Dump the Database

```console
$ vpn-switch dump > ~/backup-$(date +%F).sh
$ head -10 ~/backup-2026-05-21.sh
# vpn-switch database dump
# Generated: 2026-05-21 16:08:08

# Prologue - Transfer OLD database settings (safe minimal set for restore)
"$VPN_SWITCH_CONTEXT_SCRIPT" setenv VPN_SWITCH_TERMINAL_INTERPRETER "sh"
"$VPN_SWITCH_CONTEXT_SCRIPT" setenv VPN_SWITCH_INTERFACE_wireguard "test_wg0"
"$VPN_SWITCH_CONTEXT_SCRIPT" setenv VPN_SWITCH_PHASES_CONNECT "firewall:none vpn dns:none"
"$VPN_SWITCH_CONTEXT_SCRIPT" setenv VPN_SWITCH_PHASES_DISCONNECT "dns:none vpn firewall:none"

# openvpn protocol dump
```

The structure is:

1. **Header** — date stamp.
2. **Prologue** — `setenv` calls for the minimal env vars the restore
   process itself needs (interface, terminal interpreter, phases).
3. **Protocol body** — one block per protocol (openvpn, wireguard) with
   `import`/`link`/`add` calls.
4. **Session block** — `start` and `session save` for every saved
   session, the connect terminals pinned to `cat` around them; see
   [Step 4](#step-4-sessions-in-the-dump).
5. **Epilogue** — `setenv` calls for the rest of `.env/local/`.

---

## Step 2: Same-Host Restore (Simplest Case)

Use this for: backups that you'll restore on the same machine, snapshots
before a risky `setenv` change, or duplicating a DB to a parallel location.

```console
$ vpn-switch bootstrap ~/.vpn-switch/db-restored minimal
# Created: .session (mode 0700)
...
# Bootstrap complete: /home/user/.vpn-switch/db-restored (minimal)

$ VPN_SWITCH_BASE=~/.vpn-switch/db-restored vpn-switch restore ~/backup-2026-05-21.sh
```

`restore` reads the dump and executes it through the batch interpreter.
Both setenv and wireguard import calls run against the new DB.

The saved sessions come back with the rest (Step 4): the restore builds
each one as `start` would, without connecting.

(The `sed` deletes the lines from the `# Session dump` header through the
`# Epilogue` header inclusive. The prologue and protocol body are untouched,
and the epilogue's `setenv` lines — which follow the deleted header — still
run.)

Verify:

```console
$ ls ~/.vpn-switch/db-restored/.env/local/
VPN_SWITCH_INTERFACE_wireguard
VPN_SWITCH_PHASES_CONNECT
VPN_SWITCH_PHASES_DISCONNECT
VPN_SWITCH_TERMINAL_INTERPRETER
...

$ ls ~/.vpn-switch/db-restored/wireguard/
wg-CH-12.conf
```

Env vars and configs match the source. Done.

---

## Step 3: Cross-host Migration (with Path Rewriting)

Use this when moving a database from one machine to another with a
different home directory layout or path conventions.

The challenge: `vpn-switch dump` writes the config import lines using
**absolute source paths**. Those paths almost certainly won't exist on
the target machine. There are two ways around this:

### Approach A: Stage configs in a known location, rewrite the dump

This is the recommended approach — it's explicit and reproducible.

**On the source host (debian-host):**

```console
debian-host$ mkdir -m 700 ~/migrate && umask 077
debian-host$ vpn-switch dump > ~/migrate/backup.sh
debian-host$ tar czf ~/migrate/wg-configs.tar.gz -C $VPN_SWITCH_BASE wireguard
debian-host$ ls -la ~/migrate/backup.sh ~/migrate/wg-configs.tar.gz
-rw-------  1 user  user  1802 May 21 16:08 /home/user/migrate/backup.sh
-rw-------  1 user  user   434 May 21 16:08 /home/user/migrate/wg-configs.tar.gz
```

The archive holds your private keys in clear. It belongs in a directory
only you can read (hence `mkdir -m 700` and `umask 077`), never in a
place others can read.

(Repeat the `tar` with `openvpn` if you use OpenVPN configs.)

**Transfer to the target host:**

```console
freebsd-host$ mkdir -m 700 ~/migrate && umask 077
freebsd-host$ scp debian-host.local:migrate/backup.sh ~/migrate/debian-host-backup.sh
freebsd-host$ scp debian-host.local:migrate/wg-configs.tar.gz ~/migrate/debian-host-configs.tar.gz
```

**On the target host (freebsd-host) — extract configs to a staging dir
*outside* the new DB:**

```console
freebsd-host$ mkdir -p ~/migrate/staging
freebsd-host$ tar xzf ~/migrate/debian-host-configs.tar.gz -C ~/migrate/staging
freebsd-host$ ls ~/migrate/staging/wireguard/
wg-CH-12.conf
```

**Bootstrap the destination DB:**

```console
freebsd-host$ vpn-switch bootstrap ~/.vpn-switch/db-from-debian-host minimal
# Bootstrap complete: /home/user/.vpn-switch/db-from-debian-host (minimal)
```

**Rewrite the dump file** so `wireguard import` reads from the staging
directory instead of the (nonexistent) source path, and strip the
session block:

```console
freebsd-host$ sed \
    -e 's|/home/user/.vpn-switch/tutorial/wireguard/|/home/user/migrate/staging/wireguard/|g' \
    -e '/^# Session dump/,/^# Epilogue/d' \
    ~/migrate/debian-host-backup.sh > ~/migrate/restore.sh
```

Replace the first pattern with whatever the source's `$VPN_SWITCH_BASE`
was. Inspect the result before running:

```console
freebsd-host$ grep 'wireguard import' ~/migrate/restore.sh
"$VPN_SWITCH_CONTEXT_SCRIPT" wireguard import "/home/user/migrate/staging/wireguard/wg-CH-12.conf"
```

**Restore:**

```console
freebsd-host$ VPN_SWITCH_BASE=~/.vpn-switch/db-from-debian-host vpn-switch restore ~/migrate/restore.sh
```

**Verify:**

```console
freebsd-host$ ls ~/.vpn-switch/db-from-debian-host/.env/local/ ~/.vpn-switch/db-from-debian-host/wireguard/
.env/local:
VPN_SWITCH_INTERFACE_wireguard
VPN_SWITCH_PHASES_CONNECT
VPN_SWITCH_PHASES_DISCONNECT
VPN_SWITCH_TERMINAL_INTERPRETER

wireguard:
wg-CH-12.conf

freebsd-host$ VPN_SWITCH_BASE=~/.vpn-switch/db-from-debian-host vpn-switch wireguard list
# === WireGuard Configurations ===
#
# Configuration files:
wireguard/wg-CH-12.conf
#
# Categories: (use 'wireguard list <category>' to see contents)
```

Done — env vars and configs match the source, and you can now use the DB
to start a session as in [TUTORIAL_QUICKSTART.md](TUTORIAL_QUICKSTART.md).
Remove `~/migrate` on both hosts once the restore is verified: it holds a
second copy of your private keys.

### Approach B: Pure-tar backup (no `dump` at all)

For full-fidelity preservation (including session metadata, log retention
settings, `.tmp/` state), skip `dump` entirely and tar the whole
database directory:

```console
debian-host$ tar czf db.tar.gz -C ~ .vpn-switch/db
freebsd-host$ scp debian-host.local:db.tar.gz ~
freebsd-host$ tar xzf ~/db.tar.gz -C ~
```

Caveats:
- Session metadata refers to PIDs that don't exist on the target, so
  `session list` shows everything as `stopped`. That's expected.
- If the home-directory paths differ between hosts, the absolute paths in
  `.env/local/` and `.session/<pid>/original` become stale. Inspect with
  `grep` and rewrite if needed.

Approach A tolerates home-dir differences; Approach B is simpler when both
machines have identical paths.

---

## Step 4: Sessions in the Dump

A saved session is described the way you create one (see
[TUTORIAL_SESSIONS.md](TUTORIAL_SESSIONS.md)): start the protocol with a
configuration, then save the session under a name. The dump says exactly
that, nothing of the session's inner form (no PID, no directory, no link):

```
# Saved sessions: start + save, the connect step bound to cat (a session is built, no connection is made)
"$VPN_SWITCH_CONTEXT_SCRIPT" setenv VPN_SWITCH_INTERPRETER_wireguard_connect1 cat
"$VPN_SWITCH_CONTEXT_SCRIPT" setenv VPN_SWITCH_INTERPRETER_openvpn_connect1 cat
"$VPN_SWITCH_CONTEXT_SCRIPT" environment refresh
"$VPN_SWITCH_CONTEXT_SCRIPT" wireguard start wg-CH-12.conf
"$VPN_SWITCH_CONTEXT_SCRIPT" session save work
"$VPN_SWITCH_CONTEXT_SCRIPT" openvpn start us-office.ovpn
"$VPN_SWITCH_CONTEXT_SCRIPT" session save office
"$VPN_SWITCH_CONTEXT_SCRIPT" unsetenv VPN_SWITCH_INTERPRETER_wireguard_connect1
"$VPN_SWITCH_CONTEXT_SCRIPT" unsetenv VPN_SWITCH_INTERPRETER_openvpn_connect1
"$VPN_SWITCH_CONTEXT_SCRIPT" environment refresh
```

`start` would connect; the guard around the block binds the connect
terminals to `cat`, so the replay builds each session with its scripts
(the connect script is rendered for the target's environment, which is
what you want on another host) and connects nothing. The epilogue restores
your own pins afterwards. A session saved under two names is one `start`
and two `save` lines. Whether a session was running when you dumped is not
part of the database and is not replayed; after the import every session
is stopped, `session start <name>` resumes it.

---

## Troubleshooting

### `Restore file not found`

The dump file path passed to `restore` doesn't exist or isn't readable
by the calling user.

```console
$ vpn-switch restore ~/migrate/backup.sh
# Error: Restore file not found: /home/user/migrate/backup.sh
```

Verify with `ls -la` and use an absolute path.

### `Config already exists: wireguard/<name>.conf`

You ran the restore against a DB that already has the same config
imported (or pre-extracted the configs into the DB). `wireguard import`
fails on duplicate. Solutions:

- Use a fresh `bootstrap`'d destination DB (don't pre-populate).
- Use Approach A above with a staging dir *outside* the DB.

### Restore stops at the first failure

Restore runs the batch fail-fast (`VPN_SWITCH_BATCH_KEEP_GOING=0`, set by
`restore`): the first failing command stops the replay, the lines before it
have acted, and the command exits non-zero. Scan the output for the
`# Error:` line to find the step that failed. The usual culprit is a config
path that doesn't exist on the target host; re-run the path-rewrite `sed`
from Step 3.

### `wireguard list` shows nothing on restored DB

You probably extracted configs into a staging dir but the dump's
`wireguard import` references still pointed at the source path. Either
the import silently failed, or the configs went into a separate location.
Confirm the dump's import lines now reference the staging dir:

```console
$ grep 'wireguard import' ~/migrate/restore.sh
```

If they don't, redo the `sed` substitution.

---

## Use Cases

### Snapshot before a risky change

```console
$ vpn-switch dump > ~/snapshots/$(date +%F-%H%M).sh
$ # ...make changes...
$ # if something breaks:
$ vpn-switch bootstrap ~/.vpn-switch/rollback minimal
$ VPN_SWITCH_BASE=~/.vpn-switch/rollback vpn-switch restore ~/snapshots/2026-05-21-1530.sh
```

### Share a tested configuration with a colleague

Dump, manually trim to what you want to share (remove personal session
names and host-specific paths), and send the result. The recipient runs
`bootstrap` + `restore` against the trimmed file.

### Periodic backups

Run `vpn-switch dump > /backup/dir/$(date +%F).sh` from cron. Combine
with `tar czf /backup/dir/$(date +%F)-configs.tar.gz -C $VPN_SWITCH_BASE
wireguard openvpn` if you want a self-contained restore bundle.

---

## Next Steps

- [TUTORIAL_QUICKSTART.md](TUTORIAL_QUICKSTART.md) — first VPN connection
- [TUTORIAL_SESSIONS.md](TUTORIAL_SESSIONS.md) — saving and switching sessions
- [TUTORIAL_SUDO.md](TUTORIAL_SUDO.md) — sudo configuration for cross-user setups
