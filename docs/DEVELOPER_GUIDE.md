# vpn-switch developer guide

For whoever changes vpn-switch: a person or an agent. This is the
connected path through the engine, from a typed command to a tested
change. Every rule is a sentence you can check; where the architecture
suite (`vpn-switch-architecture-test.sh`) checks it, the test is named,
and where nothing checks it yet, that is said. Every function body below
is quoted from `include/*.sh` as it stands; every output is what the tool
printed in a sandbox database.

For depth, the guide points to the documents that already exist:
[ARCHITECTURE.md](ARCHITECTURE.md) (the model),
[COMMAND_INSPECTION.md](COMMAND_INSPECTION.md),
[DEBUGGING_GUIDE.md](DEBUGGING_GUIDE.md),
[EXIT_CODE_DESIGN.md](EXIT_CODE_DESIGN.md),
[HELP_TEMPLATE_SPEC.md](HELP_TEMPLATE_SPEC.md) and
[EXTENDING.md](EXTENDING.md) (platforms and protocols).

A sandbox for your own reading:

    ./vpn-switch.sh bootstrap ~/vsw/sand minimal
    export VPN_SWITCH_BASE=~/vsw/sand
    for f in wireguard_connect1 wireguard_disconnect1 openvpn_connect1 \
             openvpn_disconnect1 interface_destroy; do
        ./vpn-switch.sh setintp $f cat
    done
    ./vpn-switch.sh getintp wireguard_connect1      # must answer: cat

The five pins keep every command that would touch an interface from
running; check the answer before you type `start`. The examples write
`vpn-switch` for `./vpn-switch.sh` with `VPN_SWITCH_BASE` set, and use a
test configuration imported as `wg-TEST-CH-1.conf` in the category `ch`.

## 1 Ten minutes: one command from the keyboard to the effect

    $ vpn-switch start ch

Nothing in vpn-switch connects directly. A command prints text, an
interpreter reads the text, and the text is usually the next vpn-switch
command. To see one step, pin its function to `cat` (chapter 6) and type
the command again:

    $ vpn-switch setintp start cat
    $ vpn-switch start ch
    "$VPN_SWITCH_CONTEXT_SCRIPT" wireguard start ch
    $ vpn-switch unsetintp start

`start` looked in the database, found `ch` under `wireguard/` and rewrote
itself into the command of that protocol. One step further down:

    $ vpn-switch setintp wireguard_start cat
    $ vpn-switch wireguard start ch
    "$VPN_SWITCH_CONTEXT_SCRIPT" wireguard create "wg-TEST-CH-1.conf"
    $ vpn-switch unsetintp wireguard_start

The category became one configuration. `wireguard create` is a list of
steps; the first of them prepares the session, and its source is all
there is to it (`include/session.sh`):

    ___session_prepare3() {
      local session_pid="$1"
      local protocol="$2"
      local interface="$3"

      # All checks passed - output commands
      cat <<EOF
    "\$VPN_SWITCH_CONTEXT_SCRIPT" session exists "$session_pid"
    "\$VPN_SWITCH_CONTEXT_SCRIPT" session conflicts "$session_pid" "$interface"
    "\$VPN_SWITCH_CONTEXT_SCRIPT" interface check "$interface"
    "\$VPN_SWITCH_CONTEXT_SCRIPT" session create "$session_pid"
    "\$VPN_SWITCH_CONTEXT_SCRIPT" session populate "$session_pid" "$protocol" "$interface"
    EOF
    }

Three checks, then two steps that write. Each line is resolved the same
way, down to functions that print plain shell, such as
`_session_create1`:

    _session_create1() {
      local session_pid="$1"
      local session_dir="$VPN_SWITCH_BASE/.session/$session_pid"

      cat <<EOF
    $MODIFY_DIR_CREATE "$session_dir"
    $MODIFY_FILE_PERMS 0750 "$session_dir"
    echo "$session_pid" > "$session_dir/pid"
    $MODIFY_FILE_PERMS 0640 "$session_dir/pid"
    EOF
    }

The same chain is in the trace of the call,
`<db>/.log/<date>/<time>.<pid>__start1.trace` (chapter 13):

    | process_arguments: provided arguments 'start ch' resolve to function call: '__start1 'ch''
    | process_arguments: Interpreter resolved: cat
    = process_arguments: --- input to interpreter ---
    "$VPN_SWITCH_CONTEXT_SCRIPT" wireguard start ch

So: words become a function name (2), the function belongs to one of
three classes (3, 4), its output goes to an interpreter (5) chosen by a
pin (6).

## 2 Words become a function name

The rule is `to_function_call` in `include/engine.sh`:

- The words are joined with `_`. The words that are left over are the
  arguments; their number is the arity and stands as a digit at the end
  of the function's name. Every function of a module ends in a digit.
- The longest name wins. Where functions exist under the first two words
  joined, the call is resolved there first; the shorter name with one
  argument more is the fallback. The engine says so itself:

      # === STEP 1b: the LONGEST name wins -- when functions exist under the
      # concatenated prefix (curr_next), resolve there first; the arity match of
      # the shorter name (STEP 2) is the fallback. So 'filter full a b' binds
      # filter_full/2 even though filter/3 exists, and 'bundle readable x' binds
      # bundle_readable/1 beside bundle/2

- At one name the three prefixes `_`, `__`, `___` are all asked; a name
  with an arity exists once.
- No name at any level: the call resolves to `usage`, the built-in usage
  text. A wrong number of arguments and an unknown command end there
  alike.

| typed | function | arguments |
|---|---|---|
| `start ch` | `__start1` | `ch` |
| `start` | `__start0` | none |
| `stop` | `___stop0` | none |
| `wireguard start ch` | `__wireguard_start1` | `ch` |
| `session save` | `__session_save0` | none |
| `session save work` | `_session_save1` | `work` |
| `export full a b` | `__export_full2` | `a` `b` |
| `export foo a b` | `__export3` | `foo` `a` `b` |
| `setintp start cat` | `__setintp2` | `start` `cat` |
| `session save a b` | `usage` | none |

A fallback at a shorter name is an ordinary function. This one is what
`export a b` reaches when the strategy word is missing
(`include/archive.sh`):

    __export2() {
            printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" error 'export: the strategy comes first: export redacted|full|minimized <dump> <bundle>'"
    }

**The lists.** A name is not searched in the modules; it is looked up in
`ANCHOR_FUNCTIONS`. `gmake metadata` (`scripts/generate-metadata.sh`)
writes that list, the three lists by class and the map from function to
module into `vpn-switch.sh`, into every suite and into
`scripts/vpn-switch-walkthrough.sh`. Run it after every function you add,
rename or remove, and commit the result with the change: a function
missing there is not found and not tested.
(`test_sync_metadata_registration`)

## 3 The three classes

A function of a module is told by its prefix.

| class | prefix | prints | checked by |
|---|---|---|---|
| terminal | `_` | shell or text for the interpreter; never a vpn-switch line | `test_all_terminal_output` |
| combinator | `__` | exactly ONE line: `"$VPN_SWITCH_CONTEXT_SCRIPT" <command> ...` | `test_all_combinator_syntax` |
| batch combinator | `___` | any number of such lines, `#` comments, empty lines | `test_all_batch_combinator_syntax` |

- `"$VPN_SWITCH_CONTEXT_SCRIPT"` is written literally, never expanded: an
  absolute path in an emission is an error.
- The combinator's interpreter takes the first line (`head -n1`) and
  drops the rest. A combinator with several things to say is a batch.
  So it writes no command line inside a loop; a loop that searches
  leaves with `return` right after the line (`__session_conflicts2`).
  (`test_combinator_emits_once`)
- A combinator may decide; its answer is still one line. This one checks
  and answers with the act's neighbour `log` or with `error`
  (`include/session.sh`):

      __session_exists1() {
        local session_pid="$1"
        local session_dir="$VPN_SWITCH_BASE/.session/$session_pid"

        if [ -d "$session_dir" ]; then
          echo "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" error \"Session $session_pid already exists\" \"Cannot create multiple sessions in the same process\""
        else
          echo "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" log \"Session directory available for $session_pid\""
        fi
      }

- Only terminals emit shell that changes something; a combinator or a
  batch that writes, a direct call of `error()` or `log()` in a module,
  and a platform command written out by name are violations.
  (`test_architecture_violation_scanner`, the five types of
  `scripts/architecture-violation-scanner.sh`)
- Generating changes nothing: every function runs against a read-only
  database and must neither fail nor write. (`test_readonly_database`)

Unlike the three classes, plain helper functions exist in the modules
(`find_session_by_interface`, `is_pseudo_protocol`,
`session_peer_matches_interface`): silent predicates and lookups that a
function calls while generating. A helper that prints a line of the
emission is not one of them (chapter 4).

## 4 Choosing the class

The class follows from what the function has to print. Decide in this
order:

| the step has to print | class | example |
|---|---|---|
| shell that acts, or text for the user | terminal `_` | `_session_create1`, `_session_save1` |
| one next command, always the same | combinator `__` | `__session_save0` |
| one next command that depends on a question to the database or the file system | combinator `__` that asks and rewrites | `__start1`, `__restore2`, `__session_exists1` |
| several commands in a fixed order | batch `___` | `___sync0`, `___session_prepare3` |
| one command per element of a list | batch `___` that unrolls | `___stop0`, `___session_stop0` |

**When no class fits, the task is not divided yet.** A function that
wants to check, then decide, then write is three steps. Divide until each
step has a class:

- *It asks and it acts.* The question becomes a combinator that answers
  `error` or a neutral line; the act becomes a terminal; a batch names
  both in order. `___session_prepare3` in chapter 1 is this shape: the
  three checks are lines, not `if` branches around the two writes.
- *It prints the same text as its sibling.* Then one of them is not a
  terminal but a rewrite. Before commit `7456a4d` the form `session save`
  without a name was a terminal, a copy of the 40-line body of
  `_session_save1` with `default` written in:

      _session_save0() {
        local session_proto_dir="$VPN_SWITCH_BASE/session"

        # Validate FIRST - find most recent session using 'latest' symlink
        local latest_link="$session_proto_dir/latest"
        ...
        local link_path="$session_proto_dir/default"
        ...
      }

  After it, the form is a combinator of one line, and one body works:

      __session_save0() {
        echo "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" session save default"
      }

      $ vpn-switch setintp session_save cat
      $ vpn-switch session save
      "$VPN_SWITCH_CONTEXT_SCRIPT" session save default
      $ vpn-switch unsetintp session_save

- *It needs a value before it can name the next command.* A combinator in
  between finds the value and appends it (a trampoline); `__dump0` reads
  the serial and becomes `dump <serial>` (chapter 11).
- *It has nothing to do.* It prints `comment <text>`: a line that does
  nothing under `sh` and gives the reason under `cat`.

      _comment1() {
        printf '# %s\n' "$1"
      }

- *A helper would print part of the emission.* Then the helper is a step:
  give it a name as a command and write its line into the batch. What
  stays a helper returns a value to the generator and prints nothing of
  its own.

Signs that the division is missing: a copied body, a `case` on an
argument with an emitting branch per value (chapter 11, enum), a
sentinel value on an argument's place.

## 5 The run

One call is: produce (the function prints), consume (the interpreter
reads that text), combine the two exit codes. In `process_arguments`
these are `produce_with_exit | consume_with_exit` and
`combine_exit_codes`.

- **The environment is discarded.** At the top level `vpn-switch.sh`
  re-executes itself under `env -` with the variables of its database,
  and every interpreter runs in an environment rebuilt from the database
  (`run_env`). A variable in front of the command has no effect:

      $ VPN_SWITCH_TERMINAL_INTERPRETER=sh vpn-switch getenv VPN_SWITCH_TERMINAL_INTERPRETER
      # Source: .env/default/VPN_SWITCH_TERMINAL_INTERPRETER (default)
      cat

  From the process the tool takes the database (`VPN_SWITCH_BASE`) and
  what its own nested calls hand down (trace file and depth, keep-going,
  `TERM`). Everything else is set with `setenv`.
- **The function of the typed command has the caller's stdin**; the
  lines a batch runs have none (the runner gives each `/dev/null`).
- **A batch runs line by line.** The class interpreter stores the lines
  under `.tmp/` and hands the file to `batch`; the runner `_batch2`
  resolves each line anew, so each line runs under its own pin. A line
  must begin with `"$VPN_SWITCH_CONTEXT_SCRIPT" `; comments and empty
  lines are echoed.
- `batch` without a file takes the caller's stdin as its lines
  (`vpn-switch dump | vpn-switch batch`). The function passes them on as
  its emission, and the class interpreter runs them like the lines of any
  other batch (`include/database.sh`):

      ___batch0() {
        cat
      }

- **Fail-fast.** The first failing line ends the batch:

      $ cat plan.txt
      # three lines, the second fails
      "$VPN_SWITCH_CONTEXT_SCRIPT" comment one
      "$VPN_SWITCH_CONTEXT_SCRIPT" export foo a b
      "$VPN_SWITCH_CONTEXT_SCRIPT" comment three
      $ vpn-switch batch plan.txt
      # three lines, the second fails
      # one
      # Error: export: unknown strategy foo (redacted | full | minimized)

      # Batch execution stopped due to error (fail-fast mode)
      # Summary: 1 succeeded, 1 failed
      # Error: Command failed with exit 135

  With `setenv VPN_SWITCH_BATCH_KEEP_GOING 1` every line runs and the
  batch still fails:

      # three lines, the second fails
      # one
      # Error: export: unknown strategy foo (redacted | full | minimized)
      # three
      # Error: Command failed with exit 136

  (`test_batch_error_propagation`,
  `test_recursive_batch_error_propagation`,
  `test_all_batch_error_propagation_hull`,
  `test_all_batch_keep_going_precise`)
- **Exit codes.** The tool ends with 0 or 1. Inside, a batch returns
  `128 + slot`, a pointer to its record `.tmp/batch-exits/<slot>`; 135
  above is slot 7. The encoding is in
  [EXIT_CODE_DESIGN.md](EXIT_CODE_DESIGN.md). Do not change the dispatch
  or this arithmetic without announcing it: every command depends on it.

## 6 Interpreters and pins

The interpreter of a call is found in this order (`lookup_interpreter`,
`include/engine.sh`):

    local override="" pin
    for pin in "VPN_SWITCH_INTERPRETER_${mangled_with_arity}" "VPN_SWITCH_INTERPRETER_${mangled}"; do
      ! variable_is_set "$pin" || eval "override=\$$pin"
      [ -z "$override" ] || break
    done
    if [ -n "$override" ]; then
      printf '%s\n' "$override"
      exit 0
    fi
    case "$function_name" in
      ___*)
        printf '%s\n' "$VPN_SWITCH_BATCH_COMBINATOR_INTERPRETER"
        ;;
      __*)
        printf '%s\n' "$VPN_SWITCH_COMBINATOR_INTERPRETER"
        ;;
      _*)
        printf '%s\n' "$VPN_SWITCH_TERMINAL_INTERPRETER"
        ;;

1. the pin of one arity, `VPN_SWITCH_INTERPRETER_<name><arity>`;
2. the pin of the family, `VPN_SWITCH_INTERPRETER_<name>`;
3. the default of the class.

`<name>` is the function's name without its underscores:
`__wireguard_start1` is `wireguard_start1`, its family `wireguard_start`.

| class default | value | effect |
|---|---|---|
| `VPN_SWITCH_TERMINAL_INTERPRETER` | `cat` | the shell is shown, not run |
| `VPN_SWITCH_COMBINATOR_INTERPRETER` | `head -n1 \| xargs sh -c '...' --` | the one line is called |
| `VPN_SWITCH_BATCH_COMBINATOR_INTERPRETER` | `sh -c '... batch "$tmp" true'` | the lines are stored and run in order |

**vpn-switch shows by default.** A terminal without a pin prints its
shell; the user reads it and pipes it to `sh`:

    $ vpn-switch wireguard add ch
    # Create WireGuard category: ch
    mkdir -p "/home/user/vsw-guide/sand/wireguard/ch"
    chmod 0755 "/home/user/vsw-guide/sand/wireguard/ch"
    echo "# Created category: wireguard/ch" >&2
    $ vpn-switch wireguard add ch | sh
    # Created category: wireguard/ch

The profile pins to `sh` what must act for the tool to work at all
(`setenv`, `wireguard_import1`, the session steps, `wireguard_connect1`),
to `cat` what is text, and to `cut -b3-` the listings that print their
lines behind `# `:

    $ vpn-switch getintp wireguard_import1
    # Source: .env/default/VPN_SWITCH_INTERPRETER_wireguard_import1 (default)
    sh
    $ vpn-switch getintp session_list0
    # Source: .env/default/VPN_SWITCH_INTERPRETER_session_list0 (default)
    cut -b3-

- `setintp <function> <interpreter>`, `getintp <function>`, `unsetintp <function>` are shorthand
  for `setenv`, `getenv`, `unsetenv` of the pin, nothing more
  (`include/intp.sh`):

      __setintp2() {
        printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" setenv VPN_SWITCH_INTERPRETER_$1 $(sq "$2")"
      }

  A class default is set with `setenv` under its full name.
- **Never set a batch class default to `cat` to read a plan.** It prints
  its lines and runs none of them, `setenv` and `unsetenv` included. Pin
  the one function by its name.
- A database whose acts need root pins them to `sudo sh`
  ([TUTORIAL_SUDO.md](TUTORIAL_SUDO.md)); no shipped pin is `sudo sh`.
- The pin of a call is read from the store at that moment; no runner
  keeps an environment in step by hand. (`test_pin_resolved_from_store`)
  A pin set by a line of a batch governs the next line.
  (unit: `test_batch_pin_governs_next_line`)
- **Profiles.** `template/environment/VPN_SWITCH_PROFILE_MINIMAL` and
  `_ALL` list, on line 1, the variables that `bootstrap` copies into the
  database. Every entry has its template file and every template file is
  in `ALL`. (`test_profile_template_bijection`) A new pin needs the file
  and its name in the lists.
- **`getintp` may name a pin that does not apply.** `getenv` reads a
  third layer, the shipped template; the run reads only the database
  (chapter 8). In a `minimal` database:

      $ vpn-switch getintp stop
      # Source: template/environment/VPN_SWITCH_INTERPRETER_stop (template only: not in this database, no run reads it -- setenv VPN_SWITCH_INTERPRETER_stop <value> puts it in force)
      sh

  while the trace of `stop` shows the class default at work. The source
  line says it: `template only` is the shipped line, not a value in force.

## 7 The compiler and the one-process runner

`vpn-switch.sh` starts a new process for every line of a chain. One file
runs the same engine in one process and has three names; the two others
are symbolic links to it, and the name it is called by selects the mode.

| called as | mode | does |
|---|---|---|
| `vpn-switch-binary.sh <db> <command...>` | run | the whole chain in this process; what a pin would run, runs |
| `vpn-switch-compile.sh <db> <command...>` | compile | writes the script the chain amounts to, to stdout; runs no act |
| `vpn-switch-walkthrough.sh <db> <command...>` | walk | prints the tree as text, every act under a `# -- <function> <words>` line; runs nothing |

    case "${0##*/}" in
    vpn-switch-compile.sh)     ELV_MODE=compile ;;
    vpn-switch-walkthrough.sh) ELV_MODE=walk ;;
    *)                         ELV_MODE=run ;;

How it works: the file sources `vpn-switch.sh`, so every function of the
modules and the engine's `main`, `_batch2` and exit arithmetic are
functions of this process. `"$VPN_SWITCH_CONTEXT_SCRIPT"` is the word
`main`, so an emitted line, evaluated, is a call of the engine instead of
a new process. `process_arguments` is replaced by one that resolves,
collects the emission in a file and hands it on by the pin: `cat` prints,
a batch goes through `main batch`, a combinator's line through `eval`, a
terminal pinned to `sh` runs in a subshell. The database is the first
argument, not `VPN_SWITCH_BASE`.

**Run** follows the engine's exit rules: 0 or 1, fail-fast, keep-going.

    $ cat plan.txt
    "$VPN_SWITCH_CONTEXT_SCRIPT" version
    "$VPN_SWITCH_CONTEXT_SCRIPT" error boom
    "$VPN_SWITCH_CONTEXT_SCRIPT" version
    $ sh vpn-switch-binary.sh /home/user/vsw-guide/sand batch plan.txt
    db: 7c0f58a3eca650fc832cbb774076e27dbf76f44f
    source: 7c0f58a3eca650fc832cbb774076e27dbf76f44f
    # Error: boom

    # Batch execution stopped due to error (fail-fast mode)
    # Summary: 1 succeeded, 1 failed
    $ echo $?
    1

Use it where many lines run and the process per line is the cost: a
long batch, a replay of a dump, a test that calls the tool hundreds of
times.

**Walk** answers what a command would do, all levels at once, against
the database as it is. Checks are answered now; every act is shown under
the function that emits it:

    $ sh vpn-switch-walkthrough.sh /home/user/vsw-guide/sand error boom
    # -- _error1 error boom
    printf "# Error: %s\n" "boom" >&2
    exit 1

    $ sh vpn-switch-walkthrough.sh /home/user/vsw-guide/sand start ch
    ...
    # -- _wireguard_patch2 wireguard patch 62873 /home/user/vsw-guide/sand/wireguard/wg-TEST-CH-1.conf
    # Record original config
    echo "/home/user/vsw-guide/sand/wireguard/wg-TEST-CH-1.conf" > "/home/user/vsw-guide/sand/.session/62873/original"
    chmod 0640 "/home/user/vsw-guide/sand/.session/62873/original"
    ...
    # -- _wireguard_configure1 wireguard configure 62873
    ...

Use it instead of pinning one function after the other to `cat` when you
want the whole tree, and in a review to read a change's effect. A step
that depends on what an earlier act would have created shows its error
(the walk above ends with `Session not found`, because no act ran).

**Compile** writes a script: a header that names the command and the
database and sources the runner, then the acts as fragments in order. A
check stays a call (`main <words> || exit 1`), because its answer belongs
to the moment the script runs.

    $ sh vpn-switch-compile.sh /home/user/vsw-guide/sand wireguard add de
    #!/bin/sh
    # compiled by vpn-switch-compile.sh from: wireguard add de
    # database /home/user/vsw-guide/sand, 2026-11-26T05:32:43Z
    VPN_SWITCH_BASE='/home/user/vsw-guide/sand'; export VPN_SWITCH_BASE
    ELV_SOURCED=1; ELV_LIBDIR='/home/brj/git/local/vpn-switch'; . '/home/brj/git/local/vpn-switch/vpn-switch-binary.sh'          # main: the checks below ask the database when they run
    VPN_SWITCH_BATCH_KEEP_GOING=0
    # Create WireGuard category: de
    mkdir -p "/home/user/vsw-guide/sand/wireguard/de"
    chmod 0755 "/home/user/vsw-guide/sand/wireguard/de"
    echo "# Created category: wireguard/de" >&2

Use it to keep what a command did as one readable file, or to run it
later. The script needs the checkout it names.

The three modes are covered by the unit test
`test_binary_runs_in_one_process`. `scripts/vpn-switch-walkthrough.sh` is
an older, different tool (it overrides interpreters and formats a tree);
[COMMAND_INSPECTION.md](COMMAND_INSPECTION.md) describes that one.

## 8 The environment

A variable is a file; line 1 is the value, the rest is its
documentation.

| layer | path | written by | read by |
|---|---|---|---|
| local | `<db>/.env/local/<VAR>` | `setenv`, `setintp` | the run, `getenv` |
| default | `<db>/.env/default/<VAR>` | `bootstrap`, `sync` (from the profile) | the run, `getenv` |
| template | `template/environment/<VAR>` | the checkout or package | `getenv`, `help env` only |

    $ vpn-switch help env VPN_SWITCH_TERMINAL_INTERPRETER
    # Source: .env/default/VPN_SWITCH_TERMINAL_INTERPRETER (default)
    VPN_SWITCH_TERMINAL_INTERPRETER = cat

    Default interpreter for terminal functions (single underscore prefix: _).
    ...

- Local wins over default. An empty or comment-only first line in the
  local file does not hide the default.
- `setenv` writes the local file while generating and says `# Set <VAR>
  (effective next command)`; `unsetenv` removes it.
- `environment cache on|off|status` keeps the resolved environment in a
  file; `setenv`, `unsetenv` and `sync` invalidate it. When a value seems
  stale: `environment cache off`.
- **After a new version** run `vpn-switch sync`. It is a batch of four
  (`include/database.sh`):

      ___sync0() {
        echo "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" database init"
        echo "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" phases sync"
        echo "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" environment init"
        echo "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" version sync"
      }

  It refreshes the layout, the phases, `.env/default` and the version
  stamp, and leaves `.env/local` alone.
  (`test_sync_batch_combinator_output_shape`)
- A command documents every `VPN_SWITCH_*` variable its body reads with
  an `@env` line. (`test_help_env_documented`)
- A command line that shows an optional argument has a function for
  each form. (`test_help_optional_argument_answers`)

## 9 Generation time and run time

The function that generates reads the world: the database, files,
variables, the platform's commands. It burns what it found into the text
it prints. The printed text reads the world only for what an earlier
line of the same text creates.

- In `_session_create1` (chapter 1) `$session_dir` and
  `$MODIFY_DIR_CREATE` are expanded when generating; the emission
  contains `mkdir -p "/home/.../.session/93604"`, no variable.
- A list is unrolled when generating, one line per element. `stop` walks
  the protocol directories now and prints one command each
  (`include/session.sh`, comments shortened):

      ___stop0() {
        local base_dir="$VPN_SWITCH_BASE"
        [ ! -d "$base_dir" ] && return 0

        for protocol_dir in "$base_dir"/*/; do
          [ ! -d "$protocol_dir" ] && continue

          local protocol=$(basename "$protocol_dir")

          is_pseudo_protocol "$protocol" && continue

          if ! echo "$ANCHOR_FUNCTIONS" | grep -q "__${protocol}_stop"; then
            echo "# Skipping protocol '$protocol' (no stop function implemented)"
            continue
          fi

          echo "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" $protocol stop"
        done
      }

      $ vpn-switch setintp stop cat
      $ vpn-switch stop
      # Skipping protocol 'conf' (no stop function implemented)
      "$VPN_SWITCH_CONTEXT_SCRIPT" openvpn stop
      # Skipping protocol 'ovpn' (no stop function implemented)
      "$VPN_SWITCH_CONTEXT_SCRIPT" wireguard stop
      $ vpn-switch unsetintp stop

  The loop is in the generator; the emission has none.
- **No loop in the emission.** `for`, `while`, `until` in emitted shell
  are refused; the exception is waiting for the world, a `while` or
  `until` with a `sleep` in the same line. (`test_all_terminal_output`)
- A check before an act returns the act or `error`, as one combinator,
  with the facts of now in the message (`__session_exists1`, chapter 3).
- Variable addressing, `$CMD_*` when generating and `$VPN_SWITCH_*` when
  running: [ARCHITECTURE.md](ARCHITECTURE.md), "Generation time vs
  execution time".

## 10 Top-down: a new command

The method, shown on `session save [<name>]` as it stands since
`7456a4d`.

1. **Write the task as a list, without conditions.** Three or four words
   per item, one verb: *find the latest session*, *link it under the
   name*.
2. **Define the forms as a table before any code**, and strike what is
   redundant:

   | form | meaning |
   |---|---|
   | `session save <name>` | the latest session gets the name |
   | `session save` | the same, the name is `default` |

   The second row says "the same": it is not a second operation, so it
   gets no second body.
3. **The class follows the output** (chapter 4). The long form prints
   shell: a terminal. The short form prints one fixed command: a
   combinator.
4. **Bundle the checks.** What several commands ask is one combinator
   that answers `error` or a neutral line (`session exists`, `session
   conflicts`, `interface check`); a batch lists them before its acts.
5. **Name from the vocabulary** the tool already has: `check`, `exists`,
   `create`, `populate`, `validate`, `enumerate`, `inspect`, `dump`,
   `collect`. No new word for an old thing.
6. **Write the bodies.** The short form is one line (chapter 4). Platform
   commands are never written by name; a terminal uses the variables of
   the platform file (`$MODIFY_LINK_FORCE`, chapter 16).
7. **The help block** above each function (chapter 12): one `@command`
   block for the family with the optional argument in brackets, the
   other form `@internal`.
8. **The pin.** A terminal that must act without `| sh` gets its file
   `template/environment/VPN_SWITCH_INTERPRETER_<name>` and its name in
   the profile lists. `session save` has none: it shows its shell.
9. `gmake metadata`, then the test (chapter 14): the short form's
   rewrite under `cat`, the long form's emission, the error lines.

       $ vpn-switch session save
       Start a VPN session first
       printf "# Error: %s\n" "No recent session found - session/latest missing" >&2
       exit 1

   The short form reached the long one, which found no session in the
   sandbox and emitted its error.

## 11 The techniques

**An enum is a word in the path.** Each variant is a word of the command
and has its own function; no `case` on it. An unknown word names no
function, so the call falls to the shorter name with one argument more,
a combinator that writes the error line (`include/archive.sh`):

    __export3() {
            printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" error 'export: unknown strategy $1 (redacted | full | minimized)'"
    }

    __export_full2() {
            printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" export pair full '$1' '$2'"
    }

    $ vpn-switch export foo a b
    # Error: export: unknown strategy foo (redacted | full | minimized)
    $ vpn-switch export a b
    # Error: export: the strategy comes first: export redacted|full|minimized <dump> <bundle>

The word stands before the arguments, because the resolver tells words
apart only there. `filter` follows the same pattern. An enum that lives
in the data is read when generating and rewritten into the word:
`__restore2` reads the dump's format and becomes `restore v<format>`,
which binds one function per format, with `__restore3` as the fallback
behind them.

    __restore2() {
            local format=""
            format=$(sed -n "s/^# Version: //p" "$1" 2>/dev/null | head -n1)
            printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" restore 'v$(optional_get_or_else format '?')' '$1' '$2'"
    }

`stop` is the same idea over a list: the protocol found in the database
becomes the first word of the next command (`openvpn stop`, `wireguard
stop`), not an argument of a common function.

**The argument stack grows to the right.** Each step finds out one
detail and appends it; the next step receives it as its last argument
(`include/database.sh`):

    __dump0() {
      local cur=""
      cur=$(head -n1 "$VPN_SWITCH_BASE/export/serial" 2>/dev/null)
      case "$cur" in ''|*[!0-9]*) cur=0 ;; esac
      echo "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" dump \"$cur\""
    }

`dump` becomes `dump <serial>`; `restore <dump>` becomes `restore <dump>
<base>`, then `restore v<format> <dump> <base>`. Where the order does
not fit, a combinator in between reorders.

**An arity family: only the longest form works.** Every shorter form
writes only calls that carry its own words and arguments and more. It
never copies the body and never emits shell. The more is a definite
value (`session save` is `session save default`; `bootstrap <path>` is
`bootstrap <path> minimal`; `restore <dump>` adds the database), each
element unrolled (`session stop` writes `session stop <pid>` per
session), or a word of an enum. The arity never selects another
operation; a different operation gets its own word.

    __restore1() {
            printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" restore '$1' '$VPN_SWITCH_BASE'"
    }

No test checks this rule here yet, and not every family follows it yet:
`wireguard add <category>` creates a category while `wireguard add
<category> <config>` links a configuration, two operations chosen by the
arity. New code follows the rule; do not take those families as a
model.

**Optional means delegate, and the default is a useful value.** The form
without the argument determines the default and rewrites; it does not
answer with an error where a sensible value exists.

**Unrolling**: chapter 9.

**Inheriting and overriding.** The nearer wins, in three places: the pin
of an arity over the family over the class (6); local over default (8);
and the platform, where `template/platform/<os>/environment/<VAR>`
replaces `template/environment/<VAR>` when the defaults are copied
(today `VPN_SWITCH_ARCHIVER`).

**Notes from acts.** A bare `# text` line in emitted shell is a comment
for `sh` and vanishes when the terminal acts. What the user shall read is
emitted as a command that prints to stderr, as `note` does
(`include/engine.sh`):

    _note1() {
      local t
      t=$(sq "$1"); t=${t#\'}; t=${t%\'}
      printf '%s\n' "printf '# %s\\n' '$t' >&2"
    }

## 12 Help is code

Every function has a block directly above it.
(`test_help_blocks_present`)

    #@help __setintp2
    # @command setintp <function> <interpreter>
    # @summary Pin a function's interpreter: rewrite to 'setenv VPN_SWITCH_INTERPRETER_<function> <interpreter>' -- sugar for the pin's name, nothing more; a class default is set with setenv by its own name
    # @group   configuration
    # @param   function     a function name, with or without its arity digit (e.g. wireguard_list0, session_save)
    # @param   interpreter  cat | sh | sudo sh | ...
    # @example vpn-switch setintp wireguard_list0 cat
    # @see     getintp
    # @see     unsetintp
    # @see     setenv
    # @env     VPN_SWITCH_INTERPRETER_  the per-function pin prefix
    #@end

- A block is `@command` with `@summary` and `@group`, or `@internal` with
  a sentence. A family has one `@command` block; its other arities are
  `@internal arity-N sibling ...`. (`test_help_blocks_conform`)
- Every `@group` is defined, every `@see` names a command or a group,
  every `<placeholder>` has a completion source.
  (`test_help_graph_resolves`)
- An `@internal` command is absent from the overview. It is a step of the
  engine, not a way to operate the tool: never give one to a user. A
  block with `@command` and `@internal` is such a step with a full
  description: `help <command>` shows it, the overview does not.
  (`test_help_internal_hidden`)
- `help`, `help <command>`, the shell completion (`complete`) and the
  commands region of the manual are rendered from these blocks:

      $ vpn-switch help session save
      vpn-switch session save [<name>]
        Save the most-recent session (the link 'latest') under a name for later resumption. Without a name the name is default, ...

      Arguments:
        name  name to save under (left out: default, the session the rc.d service starts and restores)
      ...

- `gmake manpage` writes `docs/vpn-switch.1.md` from `vpn-switch help
  manual` (the prose parts of `template/manual/`, COMMANDS from the
  blocks, ENVIRONMENT from the `# @summary` line of each setting) and
  renders `docs/vpn-switch.1` and the HTML; run it when a public block,
  a part or a summary changed. None of the four files is edited by hand. Grammar and tags:
  [HELP_TEMPLATE_SPEC.md](HELP_TEMPLATE_SPEC.md).

## 13 Finding a fault

In this order; each step is cheaper than the next. The long form is
[DEBUGGING_GUIDE.md](DEBUGGING_GUIDE.md).

1. **The environment.** `getenv <VAR>` and `getintp <function>` name the layer
   that answers; `printenv` lists what a run sees. Most surprises are a
   local override, a stale cache or a default that `sync` has not
   refreshed.
2. **The command.** `setintp <function> cat`, type the command, read the
   emission, `unsetintp <function>`; or the whole tree at once with
   `vpn-switch-walkthrough.sh` (chapter 7).
3. **The trace.** Every call writes
   `<db>/.log/<date>/<time>.<pid>_<function>.trace` (the function's name
   with its underscores, so `start ch` is `...__start1.trace`) and a
   `.log` beside it with stderr; nested calls append to the same trace,
   indented by `>  ` per level. The lines that answer nearly everything:

       | process_arguments: provided arguments 'start ch' resolve to function call: '__start1 'ch''
       | process_arguments: Interpreter resolved: cat
       = process_arguments: --- input to interpreter ---
       "$VPN_SWITCH_CONTEXT_SCRIPT" wireguard start ch
       > process_arguments: --- output from interpreter ---
       "$VPN_SWITCH_CONTEXT_SCRIPT" wireguard start ch
       | process_arguments: producer exit code: 0
       | process_arguments: consumer exit code: 0
       | process_arguments: final EXIT_BITS: 0.0

   A trace is not `set -x`: the engine writes each line itself, with
   the depth as a prefix (`trace_log`, `include/engine.sh`, comments
   left out):

       local depth_prefix=""
       local i=0
       while [ "$i" -lt "$depth" ]; do
         depth_prefix="${depth_prefix}>  "
         i=$((i + 1))
       done

       echo "${depth_prefix}${marker} ${caller}: ${message}" >> "$VPN_SWITCH_TRACE_FILE"

   Which function, which interpreter, what the function printed, what
   the interpreter answered, and which side failed: the producer is the
   function, the consumer the interpreter. Retention is
   `VPN_SWITCH_RETENTION_DAYS_LOG` and `_TRACE` (0 writes none).
4. **The remains of a batch.** `# Error: Command failed with exit 135`
   is slot 7:

       $ cat <db>/.tmp/batch-exits/7
       0|_comment1 'one'|
       1|__export3 'foo' 'a' 'b'|

   One line per executed command: exit code, function, arguments. The
   lines of a batch combinator stay as `.tmp/batch.<slot>`.

| symptom | cause | where it shows |
|---|---|---|
| a variable before the command has no effect | the environment is discarded | `getenv` names the layer |
| a command prints shell instead of acting | that is the default; no pin | trace: `Interpreter resolved: cat` |
| `getintp` shows a pin, the command ignores it | the source says `template only`, not in the database | the source line; trace |
| `setenv` reports nothing and changes nothing | a batch class default set to `cat` | trace of `setenv` |
| the whole usage text and `Function name without underscore prefix: usage` | no function of that name and arity | chapter 2; `gmake metadata` after a new function |
| an emission contains an absolute path to the script | `$VPN_SWITCH_CONTEXT_SCRIPT` expanded while generating | `setintp <fn> cat` |
| a listing loses the first two characters of a line | the line did not start with `# ` under a `cut -b3-` pin | `getintp <fn>` |
| a batch stops and names an exit above 128 | a line failed | `.tmp/batch-exits/<code - 128>` |

## 14 Testing

**Which suite for what.**

- `vpn-switch-architecture-test.sh`: the rules of chapters 3, 5, 6, 8, 9
  and 12 for every function, with argument variations, on a database
  that is untidy on purpose (broken links, hostile names, dead
  sessions).
- `vpn-switch-unit-test.sh`: one command per test: its emission, its
  messages, its records in a sandbox. Binaries are replaced through the
  API (`setenv VPN_SWITCH_BINARY_wireguard "echo wg-quick"`), interfaces
  get unique test names.
- `vpn-switch-integration-test.sh`: fourteen stories over many commands
  with a fresh database each, only through user commands: import,
  organise, dump, restore and compare; sessions; phases; sync; install.
  `VPN_SWITCH_TEST_STORY=<n>` runs one story.
- `vpn-switch-ownership-test.sh`: the logic that decides whether an
  interface belongs to a session (`session_peer_matches_interface`,
  `_session_refresh0`), with a stub in place of `wg show`. It takes no
  arguments and is in no make target; `scripts/run-all-tests.sh` runs
  it.

**The shape of a unit test** (`test_binary_runs_in_one_process`,
shortened):

    test_binary_runs_in_one_process() {
      test_header "vpn-switch-binary.sh: the engine's exit rules in one process -- a command, fail-fast, keep-going, the three names"
      test_setup
      local bin="$(dirname "$TEST_SCRIPT")/vpn-switch-binary.sh" ...
      ...
      rc=0; sh "$bin" "$TEST_DIR" error boom > /dev/null 2>&1 || rc=$?
      if [ "$rc" -eq 1 ]; then pass "a failing command exits 1"; else fail "error via the binary: rc=$rc"; fi
      ...
    }

`test_setup` bootstraps a fresh database, sets the terminal default to
`sh` (the tests act in their sandbox) and pins `interface_destroy` to
`cat`; `run_vpn_switch` calls the tool in it; `pass` and `fail` count. A
new test is registered with `should_run_test test_<name>` in `main`.
Name a test with letters and underscores only: a digit in the name drops
it from the list a sequential run without names goes through.

**The rules.**

- Change the sandbox only through the API: a pin with `setintp`, a
  variable with `setenv`, a record with the command that owns it.
  Nothing writes into `.env/local` or the records by hand
  ([CONTRIBUTING.md](../CONTRIBUTING.md)).
- Before calling a command that would touch an interface, pin its
  terminals to `cat` through the API and check with `getintp`; if the
  answer is not `cat`, fail and return.
- Read a plan by pinning the one batch to `cat` by its name, never the
  class.
- The suite does not clean up after a test; the sandbox stays for
  reading.

**Calling.**

    sh vpn-switch-unit-test.sh --maxprocs 1 minimal test_binary_runs_in_one_process
    sh vpn-switch-architecture-test.sh --maxprocs 1 minimal false test_help_env_documented
    VPN_SWITCH_TEST_STORY=6 sh vpn-switch-integration-test.sh minimal
    sh vpn-switch-ownership-test.sh

The unit suite takes the profile, then names; the architecture suite
the profile, keep (`false`, or `true` to keep the databases), then
names. Without names the whole suite runs. Read the summary at the end,
not the exit code alone; send the output to a file.

**Which change needs which test.**

| change | test |
|---|---|
| new or renamed function | `gmake metadata`; `test_sync_metadata_registration`; the class rule picks it up |
| new command for the user | unit: its emission and its error lines |
| new word of an enum | unit: the word, and an unknown word reaching the fallback |
| new arity of a family | unit: the short form's rewrite under `cat` |
| new terminal that acts | unit: its emission; `test_readonly_database`; `test_architecture_violation_scanner` |
| new or changed batch | `test_all_batch_error_propagation_hull`, `test_all_batch_keep_going_precise` |
| new or removed variable or pin | `test_help_env_documented`, `test_profile_template_bijection` |
| changed help block | `test_help_blocks_conform`, `test_help_graph_resolves`; `gmake manpage` |
| new record | integration: the story that dumps, restores and compares |
| new platform command | the platform files of every OS; `test_architecture_violation_scanner` |
| anything about interface ownership | `vpn-switch-ownership-test.sh` |

**Duration.** A single test takes seconds to minutes. In the last full
run the architecture suite took 21 minutes and the unit suite 7: single
tests while working, the full suites overnight.

## 15 Before the commit

The pattern to look for in your own diff is the one chapter 4 removed: a
second function with the body of the first. What must be left is a line
like

    __bootstrap1() {
      echo "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" bootstrap \"$1\" minimal"
    }

(`include/database.sh`: the profile left out is `minimal`).

1. `gmake metadata` if a function was added, renamed or removed.
2. `gmake check` (syntax of the script and the suites).
3. The unit tests of the command you touched.
4. The architecture rules of the kind you touched (the table above).
5. `git diff`: no copied body, no platform command by name, no direct
   `error` or `log` call in a module.
6. `gmake manpage` if a public help block changed.
7. Commit the generated lists and documents with the change.
8. The full suites, ownership included, before a release.

## 16 What is particular to vpn-switch

**The platform layer.** No function writes `ln`, `ifconfig` or `ip` by
name. `template/platform/<os>.sh` (freebsd, linux, alpine, openbsd)
defines the commands as variables, `EXAMINE_*` for reading and
`MODIFY_*` for changing, and is sourced at start:

    freebsd.sh: MODIFY_INTERFACE_DESTROY_FMT='ifconfig %s destroy'
    linux.sh:   MODIFY_INTERFACE_DESTROY_FMT='ip link delete %s'

The one terminal that destroys an interface is built from them
(`include/session.sh`):

    _interface_destroy1() {
      local interface="$1"
      printf 'if %s %s >/dev/null 2>&1; then %s || exit 1; printf "# interface %%s destroyed (a leftover of an earlier session)\\n" "%s" >&2; else printf "# interface %%s: not there, nothing to destroy\\n" "%s" >&2; fi\n' \
        "$EXAMINE_NETWORK_INTERFACES" "$interface" "$(printf "$MODIFY_INTERFACE_DESTROY_FMT" "$interface")" "$interface" "$interface"
    }

A terminal expands them when generating (`$MODIFY_DIR_CREATE` in
`_session_create1`), so the emission is the platform's own shell and a
test on one system reads another system's spelling as a difference, not
a fault. A new command of the system is a new variable in every platform
file. (`test_architecture_violation_scanner`, type 5) Adding a platform
or a protocol: [EXTENDING.md](EXTENDING.md).

**Sessions.** A started connection is a record: `.session/<pid>/` with
`pid`, `protocol`, `interface`, `original`, `started`, the patched
configuration and the scripts `connect.sh` and `disconnect.sh`. Names
are links, `session/<name> -> ../.session/<pid>`; `latest` is written by
every start, `default` by `session save` without a name, and that one
the rc.d service starts at boot. A session is built by the chain of
chapter 1 and resumed by replaying its cached script, so a resume asks
the database nothing. Whether a session is alive and owns its interface
is decided by helpers the ownership suite tests.

**Showing first.** The terminal default is `cat`; acting is a pin or a
`| sh`. The connect and disconnect terminals are pinned to `sh` by the
profile, which is why the sandbox at the top pins them to `cat` before
anything else.

**Phases.** Connecting and disconnecting run lists of phases
(`VPN_SWITCH_PHASES_CONNECT`: firewall, vpn, dns) whose scripts live in
the database under `.include/phase/` and are refreshed by `sync`:
[ARCHITECTURE.md](ARCHITECTURE.md), "Phases and the patch step".

**The dump is the database.** `dump` prints the commands that rebuild
every record, in an order that replays:

    $ vpn-switch dump
    # vpn-switch database dump
    # Generator: vpn-switch 1 7456a4d
    # Version: 1
    ...
    "$VPN_SWITCH_CONTEXT_SCRIPT" wireguard import "$VPN_SWITCH_ARCHIVE_BASE/wireguard/wg-TEST-CH-1.conf"
    "$VPN_SWITCH_CONTEXT_SCRIPT" wireguard add ch
    "$VPN_SWITCH_CONTEXT_SCRIPT" wireguard add ch wg-TEST-CH-1.conf
    ...
    "$VPN_SWITCH_CONTEXT_SCRIPT" setenv VPN_SWITCH_INTERPRETER_wireguard_connect1 "cat"

A record a command can create must be a line the dump can write; saved
sessions are dumped inside a guard that pins the connect terminals to
`cat`, so a restore connects nothing. `export` pairs the dump with a
signed bundle of the files it names; `import` and `restore` replay only
a dump signed by the pinned key.
