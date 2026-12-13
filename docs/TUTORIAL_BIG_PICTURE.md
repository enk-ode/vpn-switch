# The Big Picture: plan your move to a VPN before you type a command

Read this first if you have never run a machine behind a VPN with a kill
switch. It installs nothing. It explains what vpn-switch is, which
questions you answer **before** you start, and how to build your setup in
small steps that each can be undone. The other tutorials are the steps;
this page is the map.

The short version:

1. Make sure you can always get back to a working connection without VPN.
2. Practise with a database that cannot hurt you.
3. Bring up the tunnel alone. Then names. Then the firewall. One at a time.
4. After each step: collect a report, go back to the normal connection,
   ask, change one thing, collect again.

## What vpn-switch is, and what it is not

Your VPN provider gives you configuration files (WireGuard or OpenVPN).
The tools of your system (`wg-quick`, `openvpn`) can bring up a tunnel
from one of them. What they do not do is the rest: decide which
resolver answers names while the tunnel is up, tell the firewall which
server the tunnel may reach, remember what was running, and take all of
it down again in the right order.

vpn-switch does that rest. It keeps:

- **a database**: a directory in your home (`~/.vpn-switch/db`) with your
  imported configurations, your settings, and the state of what runs;
- **phases**: a start is a list of steps run in order, a stop the same
  list backwards. Shipped: `firewall`, `vpn`, `dns`, and `handshake`
  (wait until the server answered);
- **backends**: each phase has one per tool. `dns:unbound`,
  `dns:resolvconf`, `firewall:pf`, `firewall:iptables`, and `:none` for
  "not through vpn-switch";
- **sessions**: what was started, so `stop` and a later `start` know it.

vpn-switch is **not** a firewall and brings none. The rule "nothing
leaves beside the tunnel" (the kill switch) is a rule of your machine,
in its own ruleset, in force whether vpn-switch runs or not. vpn-switch
only fills in the two things that change with every start: which server,
which resolver. It also does not choose a provider and cannot tell you
whether one is trustworthy.

## First of all: the way back

A kill switch that works cuts everything that is not the tunnel. A kill
switch with a mistake in it cuts everything. Before you change anything,
you need a way back that does not depend on the network:

- **Sit at the machine.** Do the first setup at its keyboard and screen,
  not over ssh. If the machine is remote, you need its console (the
  provider's web console, IPMI, a serial line) and you test that console
  *before* you begin.
- **Keep the state from before.** Copy your current firewall
  configuration and your resolver configuration to a place you will
  find again. On most desktop systems there is no firewall ruleset yet;
  then "before" is: firewall off.
- **Know the one command back, and try it.** Write it on paper. Run it
  once now, while everything still works, so you have seen what it
  prints:

  | System | Tunnel down | Firewall back to before |
  |---|---|---|
  | FreeBSD, OpenBSD (pf) | `vpn-switch stop` | `pfctl -d` (off), or `pfctl -f <your copy>` |
  | Linux (nftables) | `vpn-switch stop` | `nft flush ruleset`, or `nft -f <your copy>` |
  | Linux (iptables) | `vpn-switch stop` | `iptables-restore < <your copy>` |

  All of these need root. A firewall switched off is not a safe state to
  stay in; it is the state from which you can read documentation and try
  again.
- **A timer for remote machines.** Before you load a new ruleset over
  ssh, start a job that undoes it unless you stop the job:
  `(sleep 120; pfctl -d) &` on pf. If your session survives the load,
  kill the job. If it does not, wait two minutes.
- **Practise the way back.** Bring the normal connection up, down, up.
  When the way back is boring, go on.

The manuals for exactly this, by the people who make your system:

- FreeBSD: [Handbook, Firewalls](https://docs.freebsd.org/en/books/handbook/firewalls/),
  [pf.conf(5)](https://man.freebsd.org/pf.conf), [pfctl(8)](https://man.freebsd.org/pfctl)
- OpenBSD: [PF User's Guide](https://www.openbsd.org/faq/pf/),
  [pf.conf(5)](https://man.openbsd.org/pf.conf)
- Debian and Ubuntu: [nftables in the Debian wiki](https://wiki.debian.org/nftables),
  [the nftables wiki](https://wiki.nftables.org/)
- Alpine: [nftables in the Alpine wiki](https://wiki.alpinelinux.org/wiki/Nftables)

This page names where the systems differ and points there. It does not
retell those manuals; they are kept current, a copy here would not be.

## The states your machine goes through

"VPN on" and "VPN off" are two of six. A leak (traffic that leaves
beside the tunnel, or a name asked outside it) almost never happens
while the tunnel stands. It happens in between. For each state, decide
what may leave the machine, and then look whether it does.

1. **Before any tunnel** (after boot, after login). Decide: may the
   machine talk to the network at all? With a kill switch the answer is:
   only to the tunnel server, to get the tunnel up, and to what you
   named (your printer). Without one: everything, as today.
2. **Bring-up.** The tunnel is being built. The machine must reach the
   provider's server through the normal connection; nothing else needs
   to. Does the server have a name that must be looked up first? Then
   one name is asked outside the tunnel, and you decide whether that is
   acceptable (configurations with an address instead of a name avoid
   it).
3. **Tunnel up.** Everything goes through the tunnel, names included.
   The resolver your system asks must be the one inside the tunnel, or
   one that forwards into it.
4. **Switching** from one server to another. For a moment there is no
   tunnel. Whatever your rule for state 1 is, applies here. This is why
   the kill switch lives in the firewall and not in vpn-switch: it holds
   while vpn-switch is busy.
5. **Tear-down.** The reverse of bring-up, in reverse order: the
   resolver goes back first, then the tunnel, then the firewall's
   entries. A resolver left pointing into a tunnel that is gone gives
   you a machine where "the internet is broken" after `stop`.
6. **Failure.** The cable is pulled, the laptop sleeps and wakes in
   another network, the provider's server goes away. Nobody runs `stop`.
   Decide what should happen: traffic stops until the tunnel is back
   (kill switch), or traffic continues without it (no kill switch).
   There is no third answer, and "I did not think about it" is the
   second one.

Go through the six once on paper with your own machine in mind: a
laptop that changes networks has a different state 6 than a desktop on
a cable.

## Plan the firewall before you write it

A ruleset is easier to get right when you have written down in words
what it should say. For each state above, one line:

- what may leave on the normal connection (the uplink): the tunnel
  server on its port, and each exception by name;
- what may leave through the tunnel: everything, or less;
- what may come in: usually nothing, or ssh from your own network;
- names: asked only through the tunnel; port 53 and 853 on the uplink
  blocked;
- IPv6: either through the tunnel as well, or blocked on the uplink. A
  provider that gives you only IPv4 in the tunnel while your network
  offers IPv6 is the classic leak: the browser prefers IPv6 and goes
  around the tunnel.

Then every exception you can think of, each with a reason: the printer,
a NAS, time (NTP), the web page of a hotel wifi that wants a login
before it lets anything out (it cannot work behind a kill switch; you
switch the firewall off for that login on purpose, and on again).

With that list, [TUTORIAL_FIREWALL.md](TUTORIAL_FIREWALL.md) is short:
it starts from the example ruleset that ships with vpn-switch and shows
where each line of your list goes. It is written for pf (FreeBSD,
OpenBSD). On Linux the list is the same and the syntax is not;
`vpn-switch help env VPN_SWITCH_PHASES_CONNECT` names the firewall
backends your installation has.

## Build it in pieces

Each step works on its own and can be undone before the next. Do not
skip ahead because a step looks trivial; the point of a small step is
that when something breaks, you know which one it was.

**Step 0: install and look.** [TUTORIAL_QUICKSTART.md](TUTORIAL_QUICKSTART.md),
steps 1 and 2. Then `vpn-switch validate`: it changes nothing and says
what it finds.

**Step 1: a practice database.** Not your real one. A database is a
directory; a second one costs nothing and can be thrown away:

```console
$ vpn-switch bootstrap ~/.vpn-switch/practice minimal
$ export VPN_SWITCH_BASE=~/.vpn-switch/practice
$ vpn-switch setenv VPN_SWITCH_PHASES_CONNECT "firewall:none vpn dns:none"
$ vpn-switch setenv VPN_SWITCH_PHASES_DISCONNECT "dns:none vpn firewall:none"
```

The last two lines say: tunnel only, no firewall, no resolver through
vpn-switch. Import **one** configuration of your provider into it
(Quickstart, step 6).

**Step 2: look before it runs.** vpn-switch writes the commands it would
run and hands them to an interpreter. Make that interpreter `cat` and
you read them instead:

```console
$ vpn-switch setenv VPN_SWITCH_INTERPRETER_start cat
$ vpn-switch wireguard start <name>     # prints, runs nothing
$ vpn-switch unsetenv VPN_SWITCH_INTERPRETER_start
```

You do not have to understand every line. You should recognise the
shape: an interface is created, gets an address, routes are set. Keep
the output; it is what you show when you ask for help.

**Step 3: the tunnel alone.** Start it for real, look, stop it:

```console
$ vpn-switch wireguard start <name>
$ vpn-switch status
$ vpn-switch stop
```

While it is up: does a page load? Does a "what is my IP" page show the
provider's address? After `stop`: does the normal connection work
again? Do this three times. This is state 2, 3 and 5 without any
safety net, and that is intended: you now know the tunnel itself works,
and every later fault is in what you add.

**Step 4: names.** Replace `dns:none` with the backend for the resolver
your system runs, in both lists. Which one that is depends on the
system, and the system's own manual says how its resolver is configured:

- FreeBSD: `resolvconf` or the local `unbound`
  ([Handbook, DNS](https://docs.freebsd.org/en/books/handbook/network-servers/#network-dns),
  [resolvconf(8)](https://man.freebsd.org/resolvconf))
- OpenBSD: `unbound` or `resolvd`
  ([resolv.conf(5)](https://man.openbsd.org/resolv.conf),
  [unbound(8)](https://man.openbsd.org/unbound))
- Debian, Ubuntu, Alpine: `resolvconf`, or what `systemd-resolved`
  provides ([Debian wiki, resolv.conf](https://wiki.debian.org/resolv.conf),
  [resolved.conf(5)](https://www.freedesktop.org/software/systemd/man/latest/resolved.conf.html))

Start, look at which resolver the system now asks, stop, look again.
[DNS_TROUBLESHOOTING.md](DNS_TROUBLESHOOTING.md) has the commands.

**Step 5: the firewall, without the block.** Install the ruleset with
its tables, but leave the default block out (or the firewall in a mode
that logs instead of blocking). Start and stop; look at the tables
vpn-switch fills. Nothing can be cut yet.

**Step 6: the kill switch.** Now the block. Way back at hand, sitting
at the machine. Parse before you load (`pfctl -nf`, `nft -c -f`). Then
walk the six states and look at each: without tunnel nothing leaves;
with it everything does; pull the cable and put it back.

**Step 7: the real database.** Only now: bootstrap `~/.vpn-switch/db`,
set there what you found to work, import the rest of your
configurations, `unset VPN_SWITCH_BASE`. Remove the practice directory
when you no longer need it.

**Step 8: start at boot.** Last, because it is state 1 and 6 together
and the hardest to watch. [INSTALL.md](INSTALL.md) has the service for
each system (rc.d on FreeBSD, systemd on Debian and Ubuntu, OpenRC on
Alpine).

Test each script of your own (a custom phase, a hook) the same way:
alone first, with `cat` as its interpreter, then for real, then
together with the rest.

## The loop: collect, go back, ask, change one thing

You will get stuck; everyone does, and mostly at step 4 or 6. The way
out is always the same loop, and it works with an AI assistant as well
as with a person who knows these systems:

1. **Reproduce** the fault: start the tunnel, try what does not work.
2. **Collect** while it is still broken:
   `vpn-switch validate > ~/vpn-report.txt 2>&1; vpn-switch inspect >> ~/vpn-report.txt 2>&1`
3. **Go back**: `vpn-switch stop`, and the firewall's way back if you
   need it. You are on your normal connection again, and only now can
   you ask anyone anything.
4. **Read the report once** and replace what you do not want to show.
5. **Ask** with the report: what you did, what you expected, what
   happened, and "which single setting should I change first".
6. **Change that one thing**, look at what would run (step 2 above),
   then try.
7. **Collect again** and go back to 5 with the new report: "this
   changed, this did not".

[TUTORIAL_INSPECT.md](TUTORIAL_INSPECT.md) is this loop in detail, with a
prompt that works and with what an assistant can and cannot see.

## What goes wrong for almost everyone

- **Locked out over ssh.** The ruleset was loaded from a remote session
  without a timer. See "the way back".
- **Pings work, pages do not.** Names: the system still asks a resolver
  that the firewall no longer lets out. Step 4 was skipped or the
  backend does not match the resolver that actually runs.
- **Everything works, and nothing is protected.** A rule "pass out to
  any", added to see whether it helps, was never removed. Test state 1:
  without a tunnel, `ping` must get no answer.
- **Works on cable, not on wifi** (or the other way round). The uplink
  interface in the ruleset is the name of one of them.
  [TUTORIAL_FIREWALL.md](TUTORIAL_FIREWALL.md), "One name for the
  uplink".
- **IPv6 goes around.** A test page shows your provider's IPv4 address
  and your own IPv6 address. Decide IPv6 as described above.
- **"The internet is broken" after stop.** Tear-down did not put the
  resolver back, or was interrupted. `vpn-switch inspect` shows what the
  system asks now.
- **Two changes at once.** Then nobody, you included, knows which one
  mattered. Undo one.

How you recognise a leak, in every state: a page that shows your public
address shows the provider's (never your own); a DNS leak test shows
only the provider's resolvers; and on the uplink interface a packet
capture (`tcpdump -n -i <uplink>`) shows nothing but packets to the
tunnel server.

What you never do: load a ruleset you have not parsed; change the
firewall of a machine you cannot reach another way; paste a
configuration file or a credentials file anywhere (the report from
`inspect` is made to be shown, those files are not).

## Where to go from here

- [TUTORIAL_QUICKSTART.md](TUTORIAL_QUICKSTART.md): install, first tunnel
- [TUTORIAL_FIREWALL.md](TUTORIAL_FIREWALL.md): the kill switch in pf
- [TUTORIAL_INSPECT.md](TUTORIAL_INSPECT.md): the loop with an assistant
- [TUTORIAL_TROUBLESHOOTING.md](TUTORIAL_TROUBLESHOOTING.md): `validate`
- [TUTORIAL_SESSIONS.md](TUTORIAL_SESSIONS.md): several tunnels, switching
- [TUTORIAL_OPENVPN.md](TUTORIAL_OPENVPN.md): the same with OpenVPN
- The protocols themselves: [WireGuard](https://www.wireguard.com/quickstart/),
  [OpenVPN](https://openvpn.net/community-resources/)
