===============================================================================
Environment System and Safety-First Design
===============================================================================

vpn-switch displays commands instead of executing them. That is intentional:
you read what would run before anything runs. Which commands are shown and
which are executed is controlled by interpreter variables, per function.

-------------------------------------------------------------------------------
Why am I seeing commands instead of execution?
-------------------------------------------------------------------------------

A command such as

  vpn-switch wireguard start privacy

prepares the session and then prints the shell lines that would bring the
tunnel up. That last step, wireguard_connect, is a terminal function without
a pin, and the interpreter of such functions is
VPN_SWITCH_TERMINAL_INTERPRETER:

  cat   show the lines, run nothing (what the template ships)
  sh    run them

To run terminal functions, to see what is in force, to go back to showing:

  vpn-switch setenv VPN_SWITCH_TERMINAL_INTERPRETER sh
  vpn-switch getenv VPN_SWITCH_TERMINAL_INTERPRETER
  vpn-switch setenv VPN_SWITCH_TERMINAL_INTERPRETER cat

-------------------------------------------------------------------------------
Variables are never implicit
-------------------------------------------------------------------------------

A variable the program reads is set, or the run stops. An unset variable is
never replaced by an invented value: the call ends with

  vpn-switch: CRITICAL: variable <NAME> is not set.

and names the variable. No line of the program reads a variable with a
fallback.

Empty is not unset. A variable may be set and carry nothing; a comment or
blank first line in its file is the empty value.

A default has exactly one home: the first line of the variable's file in
template/environment/. Code carries no second copy of it.

After an update of vpn-switch that brings a new variable, a database made
before it lacks the variable, and every call on it stops until the database
is brought to the template:

  vpn-switch environment init

-------------------------------------------------------------------------------
Where a variable lives
-------------------------------------------------------------------------------

Each variable is a file: its value on line 1, its documentation below.

  .env/local/<VAR>            your override (setenv writes here, unsetenv
                              removes it)
  .env/default/<VAR>          what the profile installed (bootstrap,
                              environment init)
  template/environment/<VAR>  what vpn-switch ships: the source of .env/default
                              and the environment of a call that has no
                              database (help, bootstrap)

A run reads .env/local, then .env/default. A variable that is only in the
template is not in force for a database; getenv says so.

  vpn-switch printenv             the whole environment of a run
  vpn-switch getenv <VAR>         one variable and the layer that answered
  vpn-switch setenv <VAR> <value>
  vpn-switch unsetenv <VAR>
  vpn-switch help env <VAR>       the variable's documentation
  vpn-switch help env             the documented variables

Not settings: the variables a call takes from the shell that starts it and
hands to every step below it -- VPN_SWITCH_BASE (the database; without it
$HOME/.vpn-switch/db), the trace and log files, the batch mode. A file
of such a name in .env is documentation and is passed over.

-------------------------------------------------------------------------------
Interpreters and pins
-------------------------------------------------------------------------------

The output of every function goes to an interpreter. It is found in this
order; the first that is set and not empty wins:

  1. VPN_SWITCH_INTERPRETER_<function><arity>     the pin of one form
  2. VPN_SWITCH_INTERPRETER_<function>            the pin of the function
  3. the interpreter of the function's type:
       terminal    (one underscore)     VPN_SWITCH_TERMINAL_INTERPRETER
       combinator  (two underscores)    VPN_SWITCH_COMBINATOR_INTERPRETER
       batch       (three underscores)  VPN_SWITCH_BATCH_COMBINATOR_INTERPRETER

A pin may be absent, because every pin has a default, and a constant one:
the interpreter of its type. Those three are settings like any other and
must be present.

The type's interpreter is a safety net, not the place where a command
declares its behaviour. Most users set the terminal interpreter to sh; a
command that merely relied on it would change with that choice. Commands
whose effect must not depend on it (help, bookkeeping, completion) carry
their own pin.

Why cat is safe: a terminal function writes its data as '# ' comment lines.
Under cat you read them; under sh they do nothing.

  vpn-switch getintp <function>                 the pin of the function
  vpn-switch setintp <function> <interpreter>   pin it
  vpn-switch unsetintp <function>               remove your pin
  vpn-switch help intp <function>               the pin's documentation

-------------------------------------------------------------------------------
PATH: two contexts
-------------------------------------------------------------------------------

Every command runs in an isolated environment (env -): cleared and rebuilt
from the database for each call. Nothing of the calling shell reaches it.

  PATH             for vpn-switch itself and the interpreter of each
                   function: the tools it calls by bare name (sed, grep,
                   stat, ifconfig, pfctl, wg, ...)
  VPN_SWITCH_PATH  for the generated connect and disconnect scripts only;
                   written into them when a session is made. vpn-switch
                   itself never reads it.

The two are independent. To run the privileged step through sudo:

  vpn-switch setintp wireguard_connect 'sudo sh'

vpn-switch finds sudo through PATH; the script sudo runs finds wg-quick and
pfctl through VPN_SWITCH_PATH.

-------------------------------------------------------------------------------
Profiles, logs and traces
-------------------------------------------------------------------------------

A profile is a file template/environment/VPN_SWITCH_PROFILE_<NAME>. Its first
line lists the variables a database of that profile carries. A database must
carry every variable of its profile except pins; a call on one that does
not stops and names the variable. More: vpn-switch help profile.

Every call writes a log and a trace into .log/YYYY-MM-DD/
of the database.
VPN_SWITCH_RETENTION_DAYS_LOG and VPN_SWITCH_RETENTION_DAYS_TRACE say for how
many days; 0 turns the file off.
===============================================================================
