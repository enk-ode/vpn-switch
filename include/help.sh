#!/bin/sh
#
# SPDX-License-Identifier: BSD-2-Clause
#
# Copyright (c) 2026 Dr. Johannes Brügmann
#
# help.sh - Dynamically loaded help module
#
# Source of truth for the generated help system. The help text is assembled
# mechanically from #@help doc-blocks declared above each anchor function (see
# docs/HELP_TEMPLATE_SPEC.md). This module owns:
#   - the @defgroup taxonomy, @topic entries and the @defcompletion table (below),
#   - the renderer's caller (help_render; the renderer itself is
#     template/awk/help-render.awk),
#   - the user-facing entry points (_help0 overview, _help1.._help6 detail of
#     a command path, the topics help environment | profile | phases, the
#     manual help manual),
#   - the completion back-end (_completeN: candidates for the shell, derived
#     from the same corpus - see completion/vpn-switch.bash).
# Drift between code and help is caught by the architecture tests
# (test_help_*).

# --- Help taxonomy: overview sections, ordered by @order ---------------------
# Titles mirror the man-page COMMANDS sections 1:1 so terminal help and the man
# page render from the same model.

#@help
# @defgroup setup  Without a database
# @order   10
#   The only commands that run without an existing database. Start here on a
#   fresh install.
#@end

#@help
# @defgroup connection  Connection
# @order   20
#   Bring tunnels up and down.
#@end

#@help
# @defgroup sessions  Sessions
# @order   30
#   A session is one started VPN instance: a process plus its .session/<PID>/
#   metadata. Save, resume, inspect and reconcile them.
#@end

#@help
# @defgroup wireguard  WireGuard
# @order   40
#   Manage WireGuard configurations, categories and tunnels.
#@end

#@help
# @defgroup openvpn  OpenVPN
# @order   50
#   Manage OpenVPN configurations, groups and tunnels.
#@end

#@help
# @defgroup database  Database lifecycle
# @order   60
#   Back up, restore and refresh the database itself (sync brings it to the
#   installed source); export and import the signed pair (dump + bundle) that
#   moves it to another machine.
#@end

#@help
# @defgroup keys  Keys
# @order   65
#   The attest key: an openpgp record names the GnuPG key that signs what
#   this database exports and the signer a receiver expects (pinned).
#@end

#@help
# @defgroup configuration  Configuration
# @order   70
#   The database's environment: the profile installed and brought to the
#   template (environment init), the cache; variables and interpreter pins
#   read and changed (setenv, getenv, unsetenv, setintp, getintp), their
#   documentation (help env, help intp).
#@end

#@help
# @defgroup diagnostics  Diagnostics
# @order   80
#   Inspect current state and check health.
#@end

#@help
# @topic Reserved Session Keywords
# @group sessions
#   latest   - system-managed ownership pointer, updated on each start
#   default  - user-managed, set via 'session save' with no name
#@end

# --- Completion sources: where a usage placeholder takes its candidates ------
# One line per placeholder name as it appears in @command usages (<config>,
# <name>|<PID>, [<location>] ...). 'vpn-switch complete' (the bash-completion
# back-end) resolves a placeholder to its source here; a command block may
# override one name with '@completion <name> <source>' (e.g. <config> under
# openvpn). The source vocabulary is implemented in complete_values() below;
# architecture test C checks that every placeholder of every usage resolves.

#@help
# @defcompletion file       files
# @defcompletion path       files
# @defcompletion profile    profile
# @defcompletion VAR        env-var
# @defcompletion value      none
# @defcompletion function   interpreter-fn
# @defcompletion interpreter none
# @defcompletion command    command-path
# @defcompletion part       none
# @defcompletion words      none
# @defcompletion name       session
# @defcompletion dump       files
# @defcompletion bundle     files
# @defcompletion base       files
# @defcompletion collection files
# @defcompletion filtered   files
# @defcompletion manifest   files
# @defcompletion archive    files
# @defcompletion destination files
# @defcompletion directory  files
# @defcompletion absfile    files
# @defcompletion gnupghome  files
# @defcompletion key        none
# @defcompletion keyid      none
# @defcompletion backend    none
# @defcompletion id         none
# @defcompletion strategy   none
# @defcompletion serial     none
# @defcompletion current    none
# @defcompletion fpr        none
# @defcompletion floor      none
# @defcompletion cur        none
# @defcompletion text       none
# @defcompletion PID        pid
# @defcompletion from       session
# @defcompletion location   layer
# @defcompletion category   wireguard-category
# @defcompletion group      openvpn-group
# @defcompletion config     wireguard-config
# @defcompletion alias      none
# @defcompletion target     wireguard-config
# @defcompletion interface  none
# @defcompletion phase      phase
#@end

# --- Generated-help engine ---------------------------------------------------
# help_source_files: the files scanned for #@help doc-blocks at runtime. The
# main script is VPN_SWITCH_CONTEXT_SCRIPT; modules live under LIBDIR/include.
# Named without the anchor pattern (_…digit) so they need no doc-block.
help_source_files() {
  echo "$VPN_SWITCH_CONTEXT_SCRIPT"
  local m
  for m in "$VPN_SWITCH_LIBDIR"/include/*.sh; do
    [ -f "$m" ] || continue
    [ "$m" = "$VPN_SWITCH_CONTEXT_SCRIPT" ] && continue
    echo "$m"
  done
}

# help_render MODE [TARGET] -- feed every source with doc-blocks to
# template/awk/help-render.awk (overview | query <target> | group <target> |
# manpage | complete <words>). The blocks of the functions in ANCHOR_FUNCTIONS
# count, and the free blocks (groups, topics, the completion table). Honours
# VPN_SWITCH_DISPLAY_ANSI. Pure read of the doc-blocks.
help_render() {
  local mode="$1" target=""
  [ $# -lt 2 ] || target=$2
  local ch="" cc="" cg="" cr=""
  if [ "$VPN_SWITCH_DISPLAY_ANSI" = "1" ]; then
    ch="$COLOR_BLUE"; cc="$COLOR_CYAN"; cg="$COLOR_GRAY"; cr="$COLOR_RESET"
  fi
  help_source_files | tr '\n' '\0' | xargs -0 cat 2>>"$LOG_FILE" | awk \
    -v tool="vpn-switch" -v only="$ANCHOR_FUNCTIONS" \
    -v mode="$mode" -v target="$target" -v ctxname="" \
    -v ch="$ch" -v cc="$cc" -v cg="$cg" -v cr="$cr" \
    -f "$VPN_SWITCH_TEMPLATE_DIR/awk/help-render.awk"
}

#@help _help0
# @command help [<command>]
# @summary Show the grouped overview, or detail for a command, a group or a topic
# @group   setup
# @param   command  any command path, unquoted (session show), a group (wireguard, openvpn,
# @param            sessions, ...) or a topic (environment, profile, phases)
# @returns help text (no database required)
# @env     VPN_SWITCH_DISPLAY_ANSI  1 colours the output
# @env     VPN_SWITCH_TEMPLATE_DIR  where the renderer lives (awk/help-render.awk)
# @example vpn-switch help session
# @example vpn-switch help session show
# @see     help environment
# @see     help env
#@end
_help0() {
  local c_reset="" c_heading="" c_gray=""
  if [ "$VPN_SWITCH_DISPLAY_ANSI" = "1" ]; then
    c_reset="$COLOR_RESET"; c_heading="$COLOR_BLUE"; c_gray="$COLOR_GRAY"
  fi
  printf '%b\n' "${c_heading}vpn-switch${c_reset} - POSIX-shell VPN connection manager for FreeBSD and Linux"
  echo ""
  printf '%b\n' "Switch between WireGuard and OpenVPN servers, manage configs, and cache"
  printf '%b\n' "sessions for fast reconnects. Commands are grouped below."
  echo ""
  printf '%b\n' "${c_gray}Usage:${c_reset} vpn-switch <command> [arguments]"
  printf '%b\n' "${c_gray}Detail for any command:${c_reset} vpn-switch help <command>   ${c_gray}(e.g. vpn-switch help session show)${c_reset}"
  echo ""
  echo "----------------------------------------------------------------------"
  echo ""
  help_render overview
  echo ""
  echo "----------------------------------------------------------------------"
  printf '%b\n' "${c_gray}Concept topics:${c_reset} vpn-switch help environment | profile | phases"
  printf '%b\n' "${c_gray}A command group:${c_reset} vpn-switch help wireguard | openvpn | session"
}

#@help _help1
# @internal arity-1 sibling of 'help' (a group, a one-word command path): help_render query
#@end
_help1() {
  help_render query "$1"
}

#@help _help_environment0
# @command help environment
# @summary The concept topic: the environment system and the safety-first design (interpreters, pins, where a variable lives, profiles, unset and empty variables) -- template/manual/topic-environment.md
# @group   setup
# @env     VPN_SWITCH_TEMPLATE_DIR  where the topic text lives
# @example vpn-switch help environment
# @see     help env
# @see     help profile
# @see     setintp
#@end
_help_environment0() {
  cat "$VPN_SWITCH_TEMPLATE_DIR/manual/topic-environment.md"
}

#@help _help_environment1
# @internal arity-1 sibling of 'help environment': the word after it makes a command path (environment init), not the topic -- help_render query
#@end
_help_environment1() {
  help_render query "environment $1"
}

#@help _help_environment2
# @internal arity-2 sibling of 'help environment' (three-word command paths, e.g. environment profile valid)
#@end
_help_environment2() {
  help_render query "environment $1 $2"
}

#@help _help_profile0
# @command help profile
# @summary The concept topic: what a profile is, the shipped profiles, how a database gets and keeps one -- template/manual/topic-profile.md
# @group   setup
# @env     VPN_SWITCH_TEMPLATE_DIR  where the topic text lives
# @example vpn-switch help profile
# @see     profile show
# @see     environment init
# @see     help environment
#@end
_help_profile0() {
  cat "$VPN_SWITCH_TEMPLATE_DIR/manual/topic-profile.md"
}

#@help _help_profile1
# @internal arity-1 sibling of 'help profile': the word after it makes a command path (profile show), not the topic -- help_render query
#@end
_help_profile1() {
  help_render query "profile $1"
}

#@help _help_phases0
# @command help phases
# @summary The concept topic: the patch step and the ordered phases of connect and disconnect (firewall, vpn, dns), their backends -- template/manual/topic-phases.md
# @group   setup
# @env     VPN_SWITCH_TEMPLATE_DIR  where the topic text lives
# @example vpn-switch help phases
# @see     phases sync
# @see     help environment
#@end
_help_phases0() {
  cat "$VPN_SWITCH_TEMPLATE_DIR/manual/topic-phases.md"
}

#@help _help_phases1
# @internal arity-1 sibling of 'help phases': the word after it makes a command path (phases sync), not the topic -- help_render query
#@end
_help_phases1() {
  help_render query "phases $1"
}

#@help _help2
# @internal arity-2 sibling of 'help' (detail for two-word command paths)
#@end
_help2() {
  help_render query "$1 $2"
}

#@help _help3
# @internal arity-3 sibling of 'help' (three-word command paths, e.g. openpgp keyid valid)
#@end
_help3() {
  help_render query "$1 $2 $3"
}

#@help _help4
# @internal arity-4 sibling of 'help' (four-word command paths, e.g. help manual part print)
#@end
_help4() {
  help_render query "$1 $2 $3 $4"
}

#@help _help5
# @internal arity-5 sibling of 'help' (five-word command paths)
#@end
_help5() {
  help_render query "$1 $2 $3 $4 $5"
}

#@help _help6
# @internal arity-6 sibling of 'help' (six-word command paths)
#@end
_help6() {
  help_render query "$1 $2 $3 $4 $5 $6"
}

#@help ___help_manual0
# @command help manual
# @summary Emit the complete manual as Pandoc Markdown, part by part: the title block, the prose building blocks from template/manual/, COMMANDS from the help corpus, ENVIRONMENT from the variable templates -- one truth per content kind (gmake manpage renders docs/vpn-switch.1 from it)
# @group   setup
# @returns Pandoc Markdown on stdout (no database required)
# @example vpn-switch help manual | pandoc -s -f markdown -t man -o vpn-switch.1
# @see     help
# @see     help manual part
#@end
___help_manual0() {
  local part
  printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" help manual title"
  for part in name synopsis description; do
    printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" help manual part $part"
  done
  printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" help manual commands"
  printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" help manual environment"
  for part in files exit-status examples see-also repository license authors; do
    printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" help manual part $part"
  done
}

#@help _help_manual_title0
# @command help manual title
# @summary The Pandoc title block of the manual: name, section, author, today's date
# @group   setup
# @see     help manual
#@end
_help_manual_title0() {
  printf '%s\n' "% VPN-SWITCH(1) vpn-switch | General Commands Manual" "% Dr. Johannes Brügmann" "% $(date '+%B') $(date '+%e' | tr -d ' '), $(date '+%Y')" ""
}

#@help __help_manual_part1
# @command help manual part <part>
# @summary One part of the manual page (template/manual/<part>.md): the part is a name and its file exists: rewrite to 'help manual part print <part>', else an error line
# @group   setup
# @internal
# @see     help manual
# @env     VPN_SWITCH_TEMPLATE_DIR  where template/manual lives
#@end
__help_manual_part1() {
  local ok=yes
  case "$1" in ""|.|..|*[!A-Za-z0-9_.-]*) ok=no ;; esac
  if test "$ok" = yes && test -f "$VPN_SWITCH_TEMPLATE_DIR/manual/$1.md"; then
    printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" help manual part print '$1'"
  else
    printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" error 'help manual part: template/manual/$1.md missing (or not a part name)'"
  fi
}

#@help _help_manual_part_print1
# @command help manual part print <part>
# @summary Text terminal: the part's markdown and a blank line
# @group   setup
# @internal
# @see     help manual
# @env     VPN_SWITCH_TEMPLATE_DIR  where template/manual lives
#@end
_help_manual_part_print1() {
  cat "$VPN_SWITCH_TEMPLATE_DIR/manual/$1.md"; printf '\n'
}

#@help _help_manual_commands0
# @command help manual commands
# @summary The COMMANDS section of the manual, generated from the help corpus and grouped as 'vpn-switch help' groups it
# @group   setup
# @see     help manual
#@end
_help_manual_commands0() {
  printf '%s\n' "# COMMANDS" "" "Every command, grouped as \`vpn-switch help\` groups it. \`vpn-switch help <command>\` shows parameters, environment and examples." ""
  help_render manpage
}

#@help _help_manual_environment0
# @command help manual environment
# @summary The ENVIRONMENT section of the manual: one entry per shipped setting, its @summary as the body -- the templates ARE the corpus (help env reads the same files); profiles and interpreter pins are not listed
# @group   setup
# @env     VPN_SWITCH_TEMPLATE_DIR  the shipped templates: variables under environment/
# @env     VPN_SWITCH_BASE  named in the prose as the database
# @env     VPN_SWITCH_TERMINAL_INTERPRETER  named in the prose as the class default
# @env     VPN_SWITCH_INTERPRETER_<function>  named in the prose as the per-function pin; skipped in the list
# @env     VPN_SWITCH_PROFILE_*  skipped: profiles are install lists, not settings
# @see     help manual
# @see     help env
#@end
_help_manual_environment0() {
  local f v sm
  printf '%s\n' "# ENVIRONMENT" ""
  printf '%s\n' "\`VPN_SWITCH_BASE\` names the database (\`\$HOME/.vpn-switch/db\` when the caller's shell does not set it); it is a variable of the caller, never a value of the database. Everything else is a setting: one file per variable, the value on its first line, layered as \`.env/local\` (override, written by \`setenv\`), \`.env/default\` (the installed profile) and the shipped templates. Interpreter pins \`VPN_SWITCH_INTERPRETER_<function>\` decide per function whether emitted shell is displayed or executed: arity-specific before arity-agnostic before the class default (\`VPN_SWITCH_TERMINAL_INTERPRETER\`, default \`cat\`); \`vpn-switch help intp <function>\` shows one. Every setting below answers \`vpn-switch help env <VAR>\`." ""
  for f in "$VPN_SWITCH_TEMPLATE_DIR"/environment/*; do
    [ -f "$f" ] || continue
    v=$(basename "$f")
    case "$v" in VPN_SWITCH_PROFILE_*|VPN_SWITCH_INTERPRETER_*) continue ;; esac
    sm=$(sed -n 's/^#[[:space:]]*@summary[[:space:]]*//p' "$f" | head -n1)
    [ -n "$sm" ] || continue
    printf '%s\n' "**$v**" ":   $(printf '%s' "$sm" | sed 's/[<>|]/\\&/g')" ""
  done
}

# --- Completion back-end -----------------------------------------------------
# 'vpn-switch complete <words...>' answers the shell's completion request from
# the help corpus: literal command words come straight from the @command
# usages, placeholders resolve through @completion / @defcompletion to a
# source, and complete_values() reads that source from the database. The
# shell side (completion/vpn-switch.bash) is a thin loop over these lines.
# Output is plain candidates - interpreter pinned to cat, never executed.

# complete_words WORD... - the words typed so far, the last one under the cursor.
complete_words() {
  local cur="" words="" a
  if [ $# -gt 0 ]; then
    eval "cur=\${$#}"
    words="$1"; shift
    for a in "$@"; do words="$words$(printf '\037')$a"; done
  fi
  help_render complete "$words" | complete_expand "$cur" | sort -u
}

# complete_expand CUR - "word ..." lines pass through, "src <source> [<ctx>]"
# lines expand to values filtered by the prefix under the cursor.
complete_expand() {
  local cur="$1" line v src ctx
  while IFS= read -r line; do
    case "$line" in
      "word "*) printf '%s\n' "${line#word }" ;;
      "src "*)
        src=${line#src }; ctx=""
        case "$src" in *" "*) ctx=${src#* }; src=${src%% *} ;; esac
        complete_values "$src" "$ctx" | while IFS= read -r v; do
          case "$v" in "$cur"*|@*) printf '%s\n' "$v" ;; esac
        done ;;
    esac
  done
}

# complete_values SOURCE [CTX] - the values behind a @defcompletion source,
# read straight from the database (the list commands format for humans).
# CTX is the word typed earlier on the line for the placeholder the renderer
# names as context (none in vpn-switch). @files and @dirs are directives for
# the shell to complete paths itself.
complete_values() {
  local base="$VPN_SWITCH_BASE" d f
  case "$1" in
    files) echo "@files" ;;
    dirs)  echo "@dirs" ;;
    wireguard-config) for f in "$base"/wireguard/*.conf; do [ -e "$f" ] && printf '%s\n' "${f##*/}"; done ;;
    openvpn-config)   for f in "$base"/openvpn/*.ovpn;   do [ -e "$f" ] && printf '%s\n' "${f##*/}"; done ;;
    any-config) complete_values wireguard-config; complete_values openvpn-config ;;
    wireguard-category) for d in "$base"/wireguard/*/; do [ -d "$d" ] && basename "$d"; done ;;
    openvpn-group)      for d in "$base"/openvpn/*/;   do [ -d "$d" ] && basename "$d"; done ;;
    session) ls "$base/session"  2>/dev/null ;;
    pid)
      for d in "$base"/.session/*/; do
        d=${d%/}; d=${d##*/}
        case "$d" in ''|*[!0-9]*) ;; *) printf '%s\n' "$d" ;; esac
      done ;;
    env-var)
      {
        ls "$VPN_SWITCH_TEMPLATE_DIR/environment" 2>/dev/null
        [ -d "$base/.env/default" ] && ls "$base/.env/default" 2>/dev/null
        [ -d "$base/.env/local" ]   && ls "$base/.env/local" 2>/dev/null
      } | grep -v '^VPN_SWITCH_PROFILE_' ;;
    interpreter-fn)
      for f in $ANCHOR_FUNCTIONS; do
        f=${f#___}; f=${f#__}; f=${f#_}
        printf '%s\n' "$f" "${f%[0-9]}"
      done ;;
    phase)   printf '%s\n' $VPN_SWITCH_PHASES_CONNECT ;;
    profile) ls "$VPN_SWITCH_TEMPLATE_DIR/environment" 2>/dev/null | sed -n 's/^VPN_SWITCH_PROFILE_//p' | tr '[:upper:]' '[:lower:]' ;;
    layer)   printf '%s\n' local default template ;;
    none|*)  ;;
  esac
}

#@help _complete0
# @command complete [<words>]
# @summary Print completion candidates for a partially typed command line (bash-completion back-end)
# @group   setup
# @param   words  the words typed so far; the last one is the (possibly empty) word under the cursor
# @returns one candidate per line, sorted; the lines @files and @dirs ask the shell to complete paths
# @env     VPN_SWITCH_TEMPLATE_DIR  profiles and documented variables come from the shipped templates
# @example vpn-switch complete wireguard st
# @example vpn-switch complete session show ''
# @see help
#@end
_complete0() {
  complete_words
}

#@help _complete1
# @internal arity-1 sibling of 'complete'
#@end
_complete1() {
  complete_words "$@"
}

#@help _complete2
# @internal arity-2 sibling of 'complete'
#@end
_complete2() {
  complete_words "$@"
}

#@help _complete3
# @internal arity-3 sibling of 'complete'
#@end
_complete3() {
  complete_words "$@"
}

#@help _complete4
# @internal arity-4 sibling of 'complete'
#@end
_complete4() {
  complete_words "$@"
}

#@help _complete5
# @internal arity-5 sibling of 'complete'
#@end
_complete5() {
  complete_words "$@"
}

#@help _complete6
# @internal arity-6 sibling of 'complete'
#@end
_complete6() {
  complete_words "$@"
}

#@help _complete7
# @internal arity-7 sibling of 'complete'
#@end
_complete7() {
  complete_words "$@"
}

#@help _complete8
# @internal arity-8 sibling of 'complete'
#@end
_complete8() {
  complete_words "$@"
}

#@help _complete9
# @internal arity-9 sibling of 'complete' (the arity digit ends at 9: a tenth word gets no candidates)
#@end
_complete9() {
  complete_words "$@"
}

