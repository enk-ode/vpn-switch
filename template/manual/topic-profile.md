===============================================================================
Profiles
===============================================================================

A profile says which variables a database carries. It is a file
template/environment/VPN_SWITCH_PROFILE_<NAME>: its first line lists the
variables, the lines below describe it.

-------------------------------------------------------------------------------
What a profile does
-------------------------------------------------------------------------------

bootstrap and 'environment init' install a profile into a database:

  1. each variable the profile lists is copied from template/environment/
     into .env/default/ (mode 0600); where the platform ships its own
     template/platform/<os>/environment/<VAR>, that file is taken
  2. the profile's own file is copied beside them: the marker
     .env/default/VPN_SWITCH_PROFILE_<NAME> names the profile of the database
  3. a default the profile does not list, and the marker of another
     profile, are removed; an environment cache is dropped

Your overrides in .env/local/ are never touched.

-------------------------------------------------------------------------------
The shipped profiles
-------------------------------------------------------------------------------

  minimal   the three interpreters of the function types, the settings, and
            the pins of the commands that only display or only keep books.
            Terminal functions without a pin are shown, not run
            (VPN_SWITCH_TERMINAL_INTERPRETER is cat). What bootstrap takes
            when no profile is named.

  all       every variable of template/environment/, among them the pins
            that let the commands which change the database act when typed
            (session save, wireguard add, remove, link, ...).

  custom    an empty list to fill in: a profile of your own.

prologue and epilogue are not profiles of a database: they list the
overrides a dump writes before and after the lines that rebuild the
database.

-------------------------------------------------------------------------------
Using a profile
-------------------------------------------------------------------------------

  vpn-switch bootstrap <path>              a new database, profile minimal
  vpn-switch bootstrap <path> all          a new database, profile all
  vpn-switch profile show                  the profile of the database
  vpn-switch environment init              bring the database to its profile
  vpn-switch environment init all          change the profile of the database

After an update of vpn-switch the shipped list may name variables a database
does not hold yet. 'profile show' says so, and a call on a database that
lacks a setting of its profile stops and names it. 'environment init'
installs what is missing.

-------------------------------------------------------------------------------
A profile of your own
-------------------------------------------------------------------------------

Profiles are found by name: bootstrap and 'environment init' take <name>
when the file VPN_SWITCH_PROFILE_<NAME> (the name in capitals) lies in the
environment directory of the installed templates. 'vpn-switch printenv'
shows that place as VPN_SWITCH_TEMPLATE_DIR.

  1. copy VPN_SWITCH_PROFILE_MINIMAL there to VPN_SWITCH_PROFILE_<NAME>
  2. edit its first line: the variable names, separated by blanks, on one
     line; every name must be a file of the same directory
  3. vpn-switch bootstrap <path> <name>

A profile needs the three interpreters of the function types
(VPN_SWITCH_TERMINAL_INTERPRETER, VPN_SWITCH_COMBINATOR_INTERPRETER,
VPN_SWITCH_BATCH_COMBINATOR_INTERPRETER) and every setting the commands you
use read; a variable that is missing stops the call that reads it.

-------------------------------------------------------------------------------
See also
-------------------------------------------------------------------------------

  vpn-switch help environment      interpreters, pins, where a variable lives
  vpn-switch help env <name>       one variable and its documentation
===============================================================================
