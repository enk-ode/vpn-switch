#!/bin/sh
#
# SPDX-License-Identifier: BSD-2-Clause
#
# Copyright (c) 2026 Dr. Johannes Brügmann
#
# intp.sh - interpreter sugar (setintp / getintp / unsetintp / help intp):
# the token is a function name, the variable is its pin
# VPN_SWITCH_INTERPRETER_<function>, and the command rewrites to setenv /
# getenv / unsetenv / help env of that variable. Nothing else: the class
# defaults (VPN_SWITCH_TERMINAL_INTERPRETER, VPN_SWITCH_COMBINATOR_INTERPRETER,
# VPN_SWITCH_BATCH_COMBINATOR_INTERPRETER) are set with setenv by their name.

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
__setintp2() {
  printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" setenv VPN_SWITCH_INTERPRETER_$1 $(sq "$2")"
}

#@help __getintp1
# @command getintp <function>
# @summary Show a function's pinned interpreter: rewrite to 'getenv VPN_SWITCH_INTERPRETER_<function>'
# @group   configuration
# @param   function  a function name, with or without its arity digit
# @example vpn-switch getintp wireguard_list0
# @see     setintp
# @see     getenv
# @env     VPN_SWITCH_INTERPRETER_  the per-function pin prefix
#@end
__getintp1() {
  printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" getenv VPN_SWITCH_INTERPRETER_$1"
}

#@help __unsetintp1
# @command unsetintp <function>
# @summary Drop a function's local interpreter pin: rewrite to 'unsetenv VPN_SWITCH_INTERPRETER_<function>'; the default of the profile applies again
# @group   configuration
# @param   function  a function name, with or without its arity digit
# @example vpn-switch unsetintp wireguard_list0
# @see     setintp
# @see     unsetenv
# @env     VPN_SWITCH_INTERPRETER_  the per-function pin prefix
#@end
__unsetintp1() {
  printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" unsetenv VPN_SWITCH_INTERPRETER_$1"
}

#@help __help_intp1
# @command help intp <function> [<location>]
# @summary Show the documentation of a function's interpreter pin, from the layer that holds it (read at generation time; a function without a pin shows as 'no value in location'): rewrite to 'help intp <function> <location>', which is 'help env VPN_SWITCH_INTERPRETER_<function> <location>'
# @group   configuration
# @param   function  a function name, with or without its arity digit
# @param   location  the layer to inspect: local | default | template
# @example vpn-switch help intp wireguard_list0
# @see     help env
# @see     setintp
# @env     VPN_SWITCH_INTERPRETER_  the per-function pin prefix
#@end
__help_intp1() {
  printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" help intp '$1' '$(_env_resolve_file "VPN_SWITCH_INTERPRETER_$1" 2>/dev/null | sed -n 1p)'"
}

#@help __help_intp2
# @internal arity-2 of 'help intp' (a forced layer): rewrite to 'help env VPN_SWITCH_INTERPRETER_<function> <location>'
#@end
__help_intp2() {
  printf '%s\n' "\"\$VPN_SWITCH_CONTEXT_SCRIPT\" help env VPN_SWITCH_INTERPRETER_$1 '$2'"
}
