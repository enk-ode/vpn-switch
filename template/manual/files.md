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
