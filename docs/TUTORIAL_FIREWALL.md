# Firewall Tutorial: the kill switch is your pf.conf

vpn-switch does not bring a firewall. "Nothing leaves beside the tunnel" is
a rule of the machine, written in its own ruleset, loaded at boot and in
force whether vpn-switch runs or not. This tutorial starts from the example
ruleset that ships with vpn-switch and shows how to adapt it.

**Prerequisites:** [TUTORIAL_QUICKSTART.md](TUTORIAL_QUICKSTART.md); FreeBSD
or OpenBSD with pf. (ipfw and iptables have their own backends; the idea is
the same, the syntax is not.)

**Before you write a rule:** [TUTORIAL_BIG_PICTURE.md](TUTORIAL_BIG_PICTURE.md)
has the way back to a working connection (prepare and try it first), the
states of a machine a ruleset must cover, and the list to write down in
words before it becomes syntax.

## Who does what

- **You** write `/etc/pf.conf` once. It blocks by default on the uplink and
  names two tables and two macros.
- **vpn-switch** fills them at every `start` (firewall phase, backend `pf`)
  and reloads the ruleset:

  | File | Content | Written from |
  |---|---|---|
  | `/etc/pf.macros/interfaces` | `ext_if`, `vpn_if` | `VPN_SWITCH_EXT_IF`, the session's interface |
  | `/etc/pf.tables/vpn_remotes` | the tunnel servers | `Endpoint` / `remote` of the started config |
  | `/etc/pf.tables/vpn_dns` | the tunnel's resolver | `DNS` of the config, else `VPN_SWITCH_DNS_<protocol>` |

  The three paths are the values of `VPN_SWITCH_INTERFACES_MACRO`,
  `VPN_SWITCH_VPN_REMOTES_TABLE` and `VPN_SWITCH_VPN_DNS_TABLE`; a ruleset
  with another layout sets them with `vpn-switch setenv`.

Nothing else of your ruleset is touched.

## Step 1: Install the example

The example and the three starter files lie in the template tree
(`<libdir>/template/phase/base/firewall/pf/`; `<libdir>` is
`/usr/local/lib/vpn-switch` on FreeBSD):

```console
# cd /usr/local/lib/vpn-switch/template/phase/base/firewall/pf
# mkdir -p /etc/pf.macros /etc/pf.tables
# cp macros/interfaces /etc/pf.macros/interfaces
# cp tables/vpn_remotes tables/vpn_dns /etc/pf.tables/
# cp pf.conf.example /etc/pf.conf
```

Tell vpn-switch the name of your uplink (`ifconfig` shows it: `em0`, `re0`,
`wlan0`, ...) and put the same name into the starter file:

```console
$ vpn-switch setenv VPN_SWITCH_EXT_IF wlan0
# sed -i '' 's/^ext_if = .*/ext_if = "wlan0"/' /etc/pf.macros/interfaces
```

## Step 2: Check before you load

`pfctl -n` parses without loading. Never load a ruleset you have not parsed:
a syntax error leaves the old rules in place, a wrong rule can cut the
session you are typing in.

```console
# pfctl -nf /etc/pf.conf && echo parsed
# pfctl -f /etc/pf.conf
# sysrc pf_enable=YES && service pf start
```

On a remote machine keep a way back: `(sleep 120; pfctl -d) &` before the
load disables pf after two minutes unless you kill the job.

## Step 3: See that it holds

Without a tunnel nothing should leave:

```console
$ ping -c1 -t2 1.1.1.1          # no answer
$ vpn-switch start privacy
$ ping -c1 -t2 1.1.1.1          # answer, through the tunnel
# pfctl -t vpn_remotes -T show  # the servers of the started config
```

What the block caught is in the log: `tcpdump -n -e -ttt -i pflog0`
(`pflog_enable=YES`).

## Adapting it

Every addition goes **above** the kill-switch block and uses `quick`, so it
is decided before the default block; keep each one as narrow as the need.

**A printer or a NAS in your own network.** Outside the tunnel on purpose:

```
table <lan_hosts> persist { 192.168.50.20, 192.168.50.30 }
pass out quick on $ext_if proto tcp to <lan_hosts> port { 631, 9100, 445 } keep state
```

**ssh into this machine from your own network:**

```
pass in quick on $ext_if proto tcp from ($ext_if:network) to ($ext_if) port 22 keep state
```

**Time.** NTP outside the tunnel tells the network that a machine is here
and when; inside the tunnel it needs no rule at all. A clock that is far
off at boot can keep a tunnel from coming up (certificates, handshakes); if
that happens to you:

```
pass out quick on $ext_if proto udp to any port 123 keep state
```

**Another port for the tunnel.** Providers offer WireGuard and OpenVPN on
several ports; add yours to the two `<vpn_remotes>` lines, never a rule
"to any".

**A network behind this machine** (jails, virtual machines on a bridge):
translate it onto the tunnel only, so its traffic shares the kill switch:

```
nat on $vpn_if from 10.20.0.0/24 to any -> ($vpn_if)
pass in quick on bridge0 from 10.20.0.0/24 to any keep state
```

**IPv6.** The example blocks IPv6 on the uplink and passes only IPv4 into
the tunnel. A provider that gives you an IPv6 address in the tunnel needs
`inet6` on the last pass rule; leave the uplink block as it is.

## A host with guest networks

The same ruleset carries a machine that runs jails or virtual machines.
The picture shows the zones; pf sits in the host, between all of them.

![The zones: tunnel, uplink, three bridges](firewall-network.svg)

Read it from the top: the Internet is reached through the tunnel server
and only through it. The host has one foot in each network. A **bridge is
a network of its own**, not a part of the host: guests hang on it, the
host is its gateway (`.100`), and what may cross from one network to
another is a line in `pf.conf`.

- **Egress is one path.** A guest's packet enters on its bridge, is
  translated onto the tunnel (`nat on $vpn_if`) and leaves there. There is
  no `nat on $ext_if ... to any`: with the tunnel down a guest's packet
  ends at the same kill switch as the host's.
- **The uplink network is not trusted more than the Internet.** Your
  router and your printer are reached through named exceptions (a table
  and a `pass ... to <lan_hosts>` line), nothing else is.
- **Bridges differ by what crosses them**, for instance: on one the
  guests may talk to each other, on the next each guest sees only its
  gateway, a third takes connections and starts none (a database that
  cannot send anything anywhere if it is taken over).

### One name for the uplink: lagg0

The picture says `ext_if = lagg0`, and that needs a word. lagg(4) is
FreeBSD's link aggregation: several ports bundled into one interface, made
for redundant or faster links between switches. Here it is used for
something smaller: as **one stable name for "the way to my own network",
whichever port currently carries it.**

A laptop has a cable port (`igc0`) and wifi (`wlan0`). Without lagg the
address moves from one interface to the other when you pull the cable, and
everything that names the uplink must follow: `ext_if` in the pf macros,
the rules built on it, sshd's listen address. With lagg in failover mode
both are ports of `lagg0`; the cable is used while it has a link, wifi
takes over when it has not. The address stays on `lagg0`, `ext_if` stays
`lagg0`, and no rule changes when the cable goes:

```
# /etc/rc.conf (after the FreeBSD Handbook, "Failover Mode Between
# Ethernet and Wireless Interfaces"; the wifi port takes the cable
# port's MAC address so the network sees one machine)
ifconfig_igc0="up"
wlans_iwlwifi0="wlan0"
create_args_wlan0="wlanaddr <MAC address of igc0>"
ifconfig_wlan0="WPA"
cloned_interfaces="lagg0"
ifconfig_lagg0="up laggproto failover laggport igc0 laggport wlan0 SYNCDHCP"
```

```console
$ vpn-switch setenv VPN_SWITCH_EXT_IF lagg0
```

vpn-switch's FreeBSD service uses the same name the other way round: a
devd rule on `LINK_UP` of the uplink brings the saved session up again
when the link returns (see INSTALL.md).

A machine with one port needs none of this: `ext_if` is that port.

## What to leave alone

- The two `block out log on $ext_if` lines. Everything above them is an
  exception; without them there is no rule to except from.
- The `include` and the two `table` lines: they are the interface to
  vpn-switch.
- `block out ... port { 53, 853 }` on the uplink: one name asked outside
  the tunnel tells your network where you are going.

## When something does not work

`vpn-switch inspect` prints the loaded rules and both tables beside the
session; [TUTORIAL_INSPECT.md](TUTORIAL_INSPECT.md) shows how to read it,
alone or with an assistant.
