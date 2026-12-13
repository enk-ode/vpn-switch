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
