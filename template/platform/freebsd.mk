# FreeBSD platform install hooks
#
# Included by the top-level GNUmakefile via '-include template/platform/$(uname).mk'.
# Defines what 'gmake install' and 'gmake uninstall' do beyond the platform-
# agnostic base (script, libs, templates, helpers, docs).
#
# FreeBSD-specific: boot integration through rc.d and devd. The service
# vpn_switch brings the saved default session up before the time daemons and
# whenever its uplink reports LINK_UP. Both files are the same on every
# machine. What belongs to one machine -- the user whose database holds the
# sessions, the database, the uplink -- the admin sets with sysrc(8):
#
#   sysrc -f $(PREFIX)/etc/rc.conf.d/vpn_switch vpn_switch_user=alice \
#       vpn_switch_base=/home/alice/.vpn-switch/db vpn_switch_ifname=em0
#   sysrc vpn_switch_enable=YES; service devd restart

DEVDDIR := $(PREFIX)/etc/devd

install-platform:
	@$(INSTALL) -d -m 755 $(DESTDIR)$(RCDIR) $(DESTDIR)$(DEVDDIR)
	@$(INSTALL) -m 755 template/platform/freebsd/rc.d/vpn_switch $(DESTDIR)$(RCDIR)/vpn_switch
	@$(INSTALL) -m 644 template/platform/freebsd/devd/vpn_switch.conf $(DESTDIR)$(DEVDDIR)/vpn_switch.conf
	@echo "  → FreeBSD: installed rc.d service script and devd rule ($(DEVDDIR)/vpn_switch.conf)"
	@echo "  → settings of the machine: sysrc -f $(PREFIX)/etc/rc.conf.d/vpn_switch vpn_switch_user=... vpn_switch_base=... vpn_switch_ifname=..."
	@echo "  → enable with: sysrc vpn_switch_enable=YES; service devd restart"
	@echo "    (the user needs passwordless sudo for the connect steps: docs/TUTORIAL_SUDO.md)"

uninstall-platform:
	@rm -f $(DESTDIR)$(RCDIR)/vpn_switch $(DESTDIR)$(DEVDDIR)/vpn_switch.conf
	@echo "  → FreeBSD: removed rc.d service script and devd rule"
