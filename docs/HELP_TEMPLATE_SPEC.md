# Help Doc-Block Template — Specification

The structured comment block from which `vpn-switch help` (overview, detail
per command, cross references), the shell completion (`vpn-switch complete`)
and the COMMANDS section of the manual (`vpn-switch help manual`) are
rendered, and the rules the architecture suite holds the blocks to.

Every fact about a command (purpose, arguments, group, settings it reads,
related commands) is declared once, in a tagged comment above the function.
A block that drifts from the code is a failed test, not a stale paragraph.

---

## 1. Block shape

A help block is a run of comment lines between two sentinels. It sits
directly above the definition of a function, or it is free-floating (group
definitions, topics, the completion table).

```sh
#@help _session_refresh0
# @command session refresh
# @summary Reconcile interface ownership with the loaded peers
# @group   sessions
# @returns shell commands (re-point / remove ownership symlinks)
# @example vpn-switch session refresh
# @see     session list
# @see     session clean
#@end
_session_refresh0() {
  ...
```

- Start sentinel of a function block: `#@help <function>`. The name equals
  the function defined on the line directly below `#@end`.
- Start sentinel of a free-floating block: `#@help` alone.
- End sentinel: a line that is exactly `#@end`.
- Every line between the sentinels begins with `#`.

## 2. Tag grammar

- **Tag line:** `# @<tag> <value>`; the value may be empty (`@internal`).
- **Continuation line:** `#   <text>` appends to the body of a group or
  topic block.

Tag names are lowercase letters. A tag that section 3 does not list is an
error (`test_help_blocks_conform`), which is what catches `@parm`.

## 3. Block kinds and their tags

### 3.1 Command block

| Tag | Required | Count | Meaning |
|-----|----------|-------|---------|
| `@command <usage>` | yes | 1 | What the user types, with placeholders: `wireguard start [<category>]`. The command path is the words before the first `<` or `[`. |
| `@summary <line>` | yes | 1 | One line: the overview entry and the head of the detail view. |
| `@group <id>` | yes | 1 | The overview section the command is listed under. |
| `@param <name> <text>` | no | 0..n | One per argument, in order. |
| `@returns <text>` | no | 0..1 | What the command emits. |
| `@env <VAR> <text>` | no | 0..n | A setting the function reads, and what it means here. |
| `@example <line>` | no | 0..n | A command line that runs as written. |
| `@see <ref>` | no | 0..n | A command path or a group id. |
| `@completion <placeholder> <source>` | no | 0..n | The completion source of a placeholder of this command, where the table of section 3.5 does not fit. |
| `@internal [<text>]` | no | 0..1 | With `@command`: a step of the engine with a full description. `help <command>` shows it; the overview and the manual do not list it. |

A family (one command path, several arities) carries its public block on one
function; the other arities are internal blocks.

### 3.2 Internal block

| Tag | Required | Meaning |
|-----|----------|---------|
| `@internal <text>` | yes | The function is a step of the engine. One sentence says what it does. |

An internal block may carry `@env` lines.

### 3.3 Group definition (free-floating)

| Tag | Required | Meaning |
|-----|----------|---------|
| `@defgroup <id> <Title>` | yes | Declares the section `<id>` with its title. |
| `@order <number>` | no | Position in the overview. |
| body lines | no | The introduction of the section. |

### 3.4 Topic (free-floating)

| Tag | Required | Meaning |
|-----|----------|---------|
| `@topic <Title>` | yes | Title of a short text inside a section. |
| `@group <id>` | yes | The section it appears in. |
| body lines | no | The text. |

The long concept texts are not blocks: `help environment`, `help profile`
and `help phases` print `template/manual/topic-<name>.md`.

### 3.5 Completion sources

`vpn-switch complete <words...>` (the back end of
`completion/vpn-switch.bash`) reads the usage lines and answers what may
come next. Words and `a|b|c` alternatives come from the usage line itself. A
placeholder needs a source:

```
#@help
# @defcompletion config    wireguard-config
# @defcompletion name      session
# @defcompletion file      files
#@end
```

| Tag | Where | Meaning |
|---|---|---|
| `@defcompletion <placeholder> <source>` | the one table in `include/help.sh` | The source of every usage line that names `<placeholder>`. |
| `@completion <placeholder> <source>` | inside a command block | The source for that command only. |

- A placeholder is the name between `<` and `>`; `<name>|<PID>` names two.
  A bare word in a usage line is a command word.
- A token `<a|b>` none of whose parts is in the table is a set of literal
  alternatives.
- The sources are the cases of `complete_values()` in `include/help.sh`:
  `files`, `dirs` (the shell completes paths), `wireguard-config`,
  `openvpn-config`, `any-config`, `wireguard-category`, `openvpn-group`,
  `session`, `pid`, `env-var`, `interpreter-fn`, `phase`, `profile`,
  `layer`, `command-path` (what `help` takes), `none` (nothing is offered).
  A new source is a new case there and a new word in the list of
  `test_help_graph_resolves`.

## 4. The rules

| Rule | Holds |
|------|-------|
| `test_help_blocks_present` | Every dispatchable function has a block whose sentinel names it and that is a command block or an internal block. |
| `test_help_blocks_conform` | Every block has a known kind, known tags only, and a command block has `@summary` and `@group`. |
| `test_help_graph_resolves` | Every `@group` is defined, every `@see` names a command path or a group, every placeholder has a source and every source is known. |
| `test_help_env_documented` | A command block names every `VPN_SWITCH_*` variable the body of its function mentions (`scripts/audit-env-docs.sh`). |
| `test_help_optional_argument_answers` | A usage line that shows an optional part has a function for each form it shows. |
| `test_help_internal_hidden` | A command whose only blocks are internal is no line of the overview, and `help <command>` still shows it. |

## 5. Renderers

One renderer, `template/awk/help-render.awk`, reads the blocks of
`vpn-switch.sh` and `include/*.sh` and writes three forms:

| Caller | Form |
|--------|------|
| `vpn-switch help` | The overview: the sections in `@order`, each with its introduction, its commands (`@command` and `@summary`) and its topics. |
| `vpn-switch help <command>` | The detail: usage, summary, Arguments, Output, Environment, Examples, See also, and under Family the commands whose path starts with this one. `help <group>` shows one section. |
| `vpn-switch help manual commands` | The COMMANDS section of the manual as Pandoc Markdown. |

Only blocks of functions that exist in the running program are rendered.

## 6. The manual

`vpn-switch help manual` writes the whole manual as Pandoc Markdown, part
by part:

| Part | Source |
|------|--------|
| title block | `help manual title` |
| NAME, SYNOPSIS, DESCRIPTION, FILES, EXIT STATUS, EXAMPLES, SEE ALSO, REPOSITORY, LICENSE, AUTHORS | `template/manual/<part>.md`, written by hand |
| COMMANDS | the blocks (`help manual commands`) |
| ENVIRONMENT | the `# @summary` line of each setting in `template/environment` (`help manual environment`); `help env <VAR>` shows the whole file |

`gmake manpage` writes `docs/vpn-switch.1.md` from it and renders
`docs/vpn-switch.1`, `docs/vpn-switch.html` and `docs/index.html` (pandoc,
mandoc). The four files are committed and never edited by hand: a change
goes into a block, a part or a summary line, then `gmake manpage`.
