# Inspect Tutorial: finding a fault together with an assistant

You do not have to understand a firewall ruleset or a resolver chain to get
a VPN setup fixed. vpn-switch can write down everything it knows about its
own state in one go; an AI assistant (the examples use Claude) or a person
who knows these systems can read that and tell you which setting to change.
This tutorial shows the loop: **collect, hand over, change one thing,
collect again.**

**Prerequisites:** [TUTORIAL_QUICKSTART.md](TUTORIAL_QUICKSTART.md).
[TUTORIAL_BIG_PICTURE.md](TUTORIAL_BIG_PICTURE.md) shows where this loop
sits in building a setup step by step, and why you go back to the normal
connection before you ask.
[TUTORIAL_TROUBLESHOOTING.md](TUTORIAL_TROUBLESHOOTING.md) covers `validate`
on its own; this one adds `inspect` and the conversation.

## The two commands

| | `vpn-switch validate` | `vpn-switch inspect` |
|---|---|---|
| Says | what is wrong (`✓`, `[WARNING]`, `[ERROR]`) | what is there |
| Covers | database, binaries, phases, permissions, environment, install, version, sudo | environment and where each value comes from, system, sessions, both protocols, the phases with the loaded firewall rules, tables, resolver, logs |
| Changes anything | no | no |

Neither starts or stops a tunnel. You can run both as often as you like.

## Step 1: Collect

Reproduce the fault first (start the tunnel, try what does not work), then:

```console
$ vpn-switch validate > ~/vpn-report.txt 2>&1
$ vpn-switch inspect >> ~/vpn-report.txt 2>&1
```

Some sections need root to see anything (the loaded pf rules, `wg show`).
Where the report says `Cannot read PF rules (permission denied?)`, run the
second line with the rights your setup uses for `start`.

## Step 2: Read it once before you share it

The report is meant to be shown to someone. It is built from status
commands, not from your config files: `wg show` prints `(hidden)` for the
private key, the OpenVPN credentials appear as a path. Check that yourself
with the line below; do not take it on trust. The report does contain
things that describe **you**:

- the tunnel servers and your tunnel address,
- public keys of your peers,
- your loaded firewall rules, including addresses of your own network,
- your user name in paths, your interface names.

Check and decide:

```console
$ grep -n -i 'privatekey\|password\|auth-user-pass' ~/vpn-report.txt
```

Should print nothing but paths. Replace what you do not want to show
(`sed -i '' 's/192\.168\.1\./192.168.x./g' ~/vpn-report.txt`); a consistent
replacement does not hurt the analysis.

## Step 3: Hand it over with a question

Say what you did, what you expected, what happened, and paste the report. A
prompt that works:

> I use vpn-switch on FreeBSD 15 with pf. `vpn-switch start privacy` ends
> without an error, but no web page loads; `ping 1.1.1.1` works.
> Below is the output of `vpn-switch validate` and `vpn-switch inspect`.
> Tell me what is wrong and which single setting I should change first.
> If you need another command's output, name the command.
>
> ```
> (the content of vpn-report.txt)
> ```

Three things make the answer better:

- **One symptom**, with the command that shows it.
- **"Which single setting"**: a list of ten things to try is not help.
- **"Name the command"**: the assistant cannot look at your machine. It
  should ask for output, not guess.

## What the assistant looks at

So that you can follow the answer, here is how the report maps to faults.

**Pings work, names do not.** The DNS section:

```
### DNS Phase
DNS Server (from config): 10.2.0.1

Current DNS Configuration:
nameserver 127.0.0.1
```

and the firewall section's `VPN DNS Table:`. The resolver the system asks,
the resolver the tunnel offers and the address in the table must fit
together. Typical answer: *"Your `resolv.conf` points at a local resolver
that still forwards to your router, and the ruleset blocks port 53 on the
uplink. Set the DNS backend to the one you run:
`vpn-switch setenv VPN_SWITCH_PHASES_CONNECT "firewall vpn dns:unbound"`."*

**Nothing works at all.** The VPN section:

```
### VPN Phase
Interface: wg0

WireGuard Status:
```

A peer without a `latest handshake` line never answered: wrong key, wrong
endpoint, or the uplink does not let the tunnel out. Then the firewall
section: is the endpoint in `VPN Remotes Table:`, and does a rule pass its
port? Typical answer: *"The table holds the server, but your ruleset passes
only 51820/udp and this config uses port 443. Add 443 to the
`<vpn_remotes>` line in `/etc/pf.conf`."* (To have `start` itself notice a
tunnel without a handshake, add the `handshake` phase:
`vpn-switch help env VPN_SWITCH_HANDSHAKE_TIMEOUT`.)

**It worked yesterday.** The environment section shows for every variable
whether its value is the shipped default or yours; the version check in
`validate` shows whether the installed vpn-switch is newer than the
database. Typical answer: *"The database is from an older version; run
`vpn-switch sync`."*

**`start` asks for a password every time, or fails as a service.** The
interpreter pins in the environment section and the sudo check in
`validate`; see [TUTORIAL_SUDO.md](TUTORIAL_SUDO.md).

## Step 4: Change one thing, look before it runs

An answer names a setting. Apply it, and before you start again let
vpn-switch show you what it would now do:

```console
$ vpn-switch setenv VPN_SWITCH_PHASES_CONNECT "firewall vpn dns:unbound"
$ vpn-switch setenv VPN_SWITCH_INTERPRETER_start cat
$ vpn-switch start privacy          # prints the commands, runs nothing
$ vpn-switch unsetenv VPN_SWITCH_INTERPRETER_start
```

You can paste that output back too: *"This is what it would run now. Is
that what you meant?"* Every `setenv` is undone by `unsetenv <VAR>`; the
shipped value comes back.

## Step 5: Collect again

```console
$ vpn-switch stop; vpn-switch start privacy
$ vpn-switch validate > ~/vpn-report.txt 2>&1; vpn-switch inspect >> ~/vpn-report.txt 2>&1
```

Fixed: done. Not fixed: hand over the new report and say what changed and
what did not. Keep it to one change per round; two changes at once and
nobody knows which one mattered.

## Where the assistant's help ends

- It reads what you paste. A fault that is not in the report (a provider
  outage, a cable) it can only suspect.
- Ask it **why** before a change to `/etc/pf.conf`, and parse before you
  load (`pfctl -nf /etc/pf.conf`, see
  [TUTORIAL_FIREWALL.md](TUTORIAL_FIREWALL.md)). A rule that opens the
  uplink "to see if it helps" removes the kill switch; decline that one.
- Never paste a config file from `wireguard/` or `openvpn/`, nor the
  credentials file. The report is enough.

## Going deeper

When the report is clean and the fault remains, the next layer is what each
command rewrites to and what it ran:
[DEBUGGING_GUIDE.md](DEBUGGING_GUIDE.md). Its traces can be handed over the
same way, with the same reading-before-sharing.
