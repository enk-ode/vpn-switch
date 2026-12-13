===============================================================================
Phases and the Patch Step
===============================================================================

Connecting a VPN is more than bringing the tunnel up: the firewall is
adjusted, DNS is set, sometimes more. vpn-switch expresses that as a short,
ordered list of phases, and before it connects it patches a copy of the
provider's configuration.

-------------------------------------------------------------------------------
The patch step
-------------------------------------------------------------------------------

Provider configurations are mostly written for Linux. A WireGuard file may
carry DNS hooks such as

  PostUp   = resolvconf -a %i -m 0 -x
  PostDown = resolvconf -d %i

vpn-switch never runs the imported file as it is. At start it patches a
session copy; the imported file stays the provider's:

  - lines that call resolvconf are taken out (DNS belongs to the dns phase)
  - other hooks, which the VPN program would run as root, are taken out or
    kept as VPN_SWITCH_HOOKS_wireguard and VPN_SWITCH_HOOKS_openvpn say
    (strip | keep)
  - OpenVPN: the up and down scripts, daemon mode and the interface are set

To see the patched configuration without connecting:

  vpn-switch wireguard patch <config>
  vpn-switch openvpn patch <config>

-------------------------------------------------------------------------------
Phases
-------------------------------------------------------------------------------

Connect and disconnect are lists of phases, run in order. As shipped:

  VPN_SWITCH_PHASES_CONNECT      firewall vpn dns
  VPN_SWITCH_PHASES_DISCONNECT   dns vpn firewall
  VPN_SWITCH_PHASES_INSPECT      firewall vpn dns

A phase is generated from a backend script; the backend is the tool that
fits the machine:

  firewall   pf | ipfw | iptables | none
  dns        resolvconf | unbound | djbdns | dnsmasq | none

An entry of the list is  phase[:backend][@profile]

  vpn-switch setenv VPN_SWITCH_PHASES_CONNECT "firewall:pf vpn dns:unbound"
  vpn-switch setenv VPN_SWITCH_PHASES_DISCONNECT "dns:unbound vpn firewall:pf"

  :backend   the tool for that phase (the lists above)
  @profile   a directory of backend scripts in the database:
             .include/phase/<profile>/<phase>/<backend>.sh. Without @profile
             the directory is 'default', a link to 'base'.

An entry without backend and profile is the script of the protocol itself:
.include/phase/<protocol>/connect/<phase>.sh, and the same under disconnect.

Every entry must resolve to a script, or no connect script is generated: a
phase is never dropped silently. To leave a phase out on purpose, name the
backend none ("firewall:none").

The phase scripts of a database are copies of the installed templates.
After an update of vpn-switch they are brought up to date and shown with

  vpn-switch phases sync
  vpn-switch phases inspect

-------------------------------------------------------------------------------
A backend of your own
-------------------------------------------------------------------------------

A backend is a small shell script. The template to start from is

  $VPN_SWITCH_LIBDIR/template/phase/base/user-template.sh

('vpn-switch printenv' shows VPN_SWITCH_LIBDIR). It documents the variables
that are expanded when the connect script is generated (the interface, the
session directory, the configuration file, the DNS server, the remote
addresses), so the backend is plain shell.

-------------------------------------------------------------------------------
See also
-------------------------------------------------------------------------------

  vpn-switch help environment      interpreters, PATH, environment isolation
  vpn-switch help phases sync      the command that refreshes the scripts
  vpn-switch help env PHASES_CONNECT
===============================================================================
