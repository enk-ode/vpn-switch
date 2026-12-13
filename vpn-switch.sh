#!/bin/sh
#
# SPDX-License-Identifier: BSD-2-Clause
#
# Copyright (c) 2026 Dr. Johannes Brügmann
# === AUTO-GENERATED METADATA (make metadata) ===
# Terminal functions (single underscore): output shell commands
# Combinator functions (double underscore): output single vpn-switch command
# Batch-combinator functions (triple underscore): output multiple vpn-switch commands
TERMINAL_FUNCTIONS="_comment1 _note1 _error1 _error2 _error3 _fail2 _log1 _log2 _log3  _wireguard_collect0 _openvpn_collect0 _export_fresh1 _dump_header1 _restore_prune2 _filter_write3 _bundle_pack2 _seal_write2 _incoming_remove1 _extract_unpack2 _attest_sign2 _lift1 _database_init0 _profile_show0 _environment_install1 _environment_cache1 _lift3 _setenv2 _getenv1 _unsetenv1 _batch2 _printenv0 _version_sync0 _version0 _link2 _remove1 _help0 _help1 _help_environment0 _help_environment1 _help_environment2 _help_profile0 _help_profile1 _help_phases0 _help_phases1 _help2 _help3 _help4 _help5 _help6 _help_manual_title0 _help_manual_part_print1 _help_manual_commands0 _help_manual_environment0 _complete0 _complete1 _complete2 _complete3 _complete4 _complete5 _complete6 _complete7 _complete8 _complete9 _help_env0 _help_env2 _database_enumerate0 _system_inspect0 _logs_inspect0 _phases_inspect0 _summary_inspect0 _prologue_inspect0 _key_import_copy3 _key_collect_files2 _manifest_write2 _openpgp_record2 _openpgp_record3 _openpgp_prerequisites0 _openvpn_patch2 _openvpn_configure1 _openvpn_connect1 _openvpn_disconnect1 _openvpn_patch1 _openvpn_enumerate0 _openvpn_import1 _openvpn_list0 _openvpn_group_list1 _openvpn_add1 _openvpn_add3 _openvpn_link2 _openvpn_remove1 _openvpn_remove2 _openvpn_validate0 _openvpn_info1 _phases_copy0 _provenance_serial1 _provenance_file5 _provenance_import_copy2 _provenance_collect0 _provenance_list1 _status0 _session_list0 _session_show1 _session_remove1 _session_connect1 _session_save1 _session_clean0 _session_refresh0 _session_validate0 _session_enumerate0 _session_describe0 _session_create1 _interface_destroy1 _session_populate3 _logs_validate0 _logs_clean0 _phases_validate0 _database_validate0 _binaries_validate0 _network_validate0 _permissions_validate0 _environment_validate0 _install_validate0 _version_validate0 _sudo_validate0 _wireguard_patch2 _wireguard_configure1 _wireguard_connect1 _wireguard_disconnect1 _wireguard_enumerate0 _wireguard_import1 _wireguard_list0 _wireguard_category_list1 _wireguard_add1 _wireguard_add3 _wireguard_link2 _wireguard_remove1 _wireguard_remove2 _wireguard_validate0 _wireguard_patch1 _wireguard_info1"
COMBINATOR_FUNCTIONS="__export3 __export2 __export_redacted2 __export_full2 __export_minimized2 __export_pair3 __dump_readable1 __archive_key_pinned0 __restore1 __restore2 __restore_v12 __restore_v13 __restore_v14 __restore_v15 __restore3 __restore_serial_admissible3 __restore_base_exists1 __restore_replay2 __filter2 __filter_default2 __filter3 __filter_redacted2 __filter_full2 __filter_minimized2 __collection_readable1 __archiver_set0 __bundle_archive_absolute1 __bundle_manifest_beside1 __bundle_collection_inside1 __bundle_readable1 __seal_absent1 __attest_absent1 __seal_present1 __seal_matches2 __incoming_clear1 __extractor_set0 __extract_destination_absolute1 __extract_destination_empty1 __import2 __import_bootstrap2 __import3 __import4 __import5 __import6 __attest_file_exists1 __openpgp_record_complete1 __attest_signer_pinned2 __bootstrap1 __environment_profile_valid1 __environment_init0 __environment_cache0 __phases_lift1 __init0 __dump0 __batch1 __import1 __help_manual_part1 __help_env1 __setintp2 __getintp1 __unsetintp1 __help_intp1 __help_intp2 __key_name_valid1 __base_element_exists1 __key_record_exists2 __manifest_named1 __manifest_entries_hashable1 __manifest_readable1 __manifest_base_exists1 __manifest_tree_matches2 __openpgp_keyid_valid1 __openpgp_import2 __openpgp_collect1 __openvpn_start0 __openvpn_start1 __openvpn_stop1 __openvpn_list1 __openvpn_add2 __openvpn_help0 __provenance_serial0 __provenance_add2 __provenance_add3 __provenance_add4 __provenance_add5 __provenance_add6 __provenance_bundle_readable1 __provenance_receipt5 __provenance_receipt_same3 __provenance_id_valid1 __provenance_import_place2 __provenance_list0 __session_disconnect1 __session_stop1 __session_show0 __session_start0 __session_start1 __session_save0 __session_help0 __session_exists1 __session_conflicts2 __interface_check1 __stop1 __start1 __start0 __wireguard_start0 __wireguard_start1 __wireguard_stop1 __wireguard_list1 __wireguard_add2 __wireguard_help0"
BATCH_COMBINATOR_FUNCTIONS="___collect0 ___export_pair4 ___restore_v16 ___bundle2 ___seal2 ___seal_verify2 ___extract2 ___import_bootstrap5 ___import_bootstrap6 ___import7 ___attest2 ___attest_verify2 ___bootstrap2 ___environment_init1 ___environment_refresh0 ___init1 ___dumpenv1 ___dump1 ___batch0 ___sync0 ___list0 ___help_manual0 ___environment_inspect0 ___inspect0 ___key_import3 ___manifest2 ___manifest_attest2 ___manifest_verify3 ___manifest_match2 ___openpgp_add2 ___openpgp_add3 ___openpgp_dump0 ___openpgp_collect0 ___openvpn_create1 ___openvpn_stop0 ___openvpn_inspect0 ___openvpn_clean0 ___openvpn_dump0 ___phases_sync1 ___phases_sync0 ___provenance_add7 ___provenance_import2 ___provenance_dump0 ___session_stop0 ___session_switch1 ___session_switch2 ___session_dump0 ___session_inspect0 ___session_prepare3 ___stop0 ___validate0 ___wireguard_create1 ___wireguard_inspect0 ___wireguard_stop0 ___wireguard_clean0 ___wireguard_clean1 ___wireguard_dump0"
ANCHOR_FUNCTIONS="_comment1 _note1 _error1 _error2 _error3 _fail2 _log1 _log2 _log3  _wireguard_collect0 _openvpn_collect0 _export_fresh1 _dump_header1 _restore_prune2 _filter_write3 _bundle_pack2 _seal_write2 _incoming_remove1 _extract_unpack2 _attest_sign2 _lift1 _database_init0 _profile_show0 _environment_install1 _environment_cache1 _lift3 _setenv2 _getenv1 _unsetenv1 _batch2 _printenv0 _version_sync0 _version0 _link2 _remove1 _help0 _help1 _help_environment0 _help_environment1 _help_environment2 _help_profile0 _help_profile1 _help_phases0 _help_phases1 _help2 _help3 _help4 _help5 _help6 _help_manual_title0 _help_manual_part_print1 _help_manual_commands0 _help_manual_environment0 _complete0 _complete1 _complete2 _complete3 _complete4 _complete5 _complete6 _complete7 _complete8 _complete9 _help_env0 _help_env2 _database_enumerate0 _system_inspect0 _logs_inspect0 _phases_inspect0 _summary_inspect0 _prologue_inspect0 _key_import_copy3 _key_collect_files2 _manifest_write2 _openpgp_record2 _openpgp_record3 _openpgp_prerequisites0 _openvpn_patch2 _openvpn_configure1 _openvpn_connect1 _openvpn_disconnect1 _openvpn_patch1 _openvpn_enumerate0 _openvpn_import1 _openvpn_list0 _openvpn_group_list1 _openvpn_add1 _openvpn_add3 _openvpn_link2 _openvpn_remove1 _openvpn_remove2 _openvpn_validate0 _openvpn_info1 _phases_copy0 _provenance_serial1 _provenance_file5 _provenance_import_copy2 _provenance_collect0 _provenance_list1 _status0 _session_list0 _session_show1 _session_remove1 _session_connect1 _session_save1 _session_clean0 _session_refresh0 _session_validate0 _session_enumerate0 _session_describe0 _session_create1 _interface_destroy1 _session_populate3 _logs_validate0 _logs_clean0 _phases_validate0 _database_validate0 _binaries_validate0 _network_validate0 _permissions_validate0 _environment_validate0 _install_validate0 _version_validate0 _sudo_validate0 _wireguard_patch2 _wireguard_configure1 _wireguard_connect1 _wireguard_disconnect1 _wireguard_enumerate0 _wireguard_import1 _wireguard_list0 _wireguard_category_list1 _wireguard_add1 _wireguard_add3 _wireguard_link2 _wireguard_remove1 _wireguard_remove2 _wireguard_validate0 _wireguard_patch1 _wireguard_info1   __export3 __export2 __export_redacted2 __export_full2 __export_minimized2 __export_pair3 __dump_readable1 __archive_key_pinned0 __restore1 __restore2 __restore_v12 __restore_v13 __restore_v14 __restore_v15 __restore3 __restore_serial_admissible3 __restore_base_exists1 __restore_replay2 __filter2 __filter_default2 __filter3 __filter_redacted2 __filter_full2 __filter_minimized2 __collection_readable1 __archiver_set0 __bundle_archive_absolute1 __bundle_manifest_beside1 __bundle_collection_inside1 __bundle_readable1 __seal_absent1 __attest_absent1 __seal_present1 __seal_matches2 __incoming_clear1 __extractor_set0 __extract_destination_absolute1 __extract_destination_empty1 __import2 __import_bootstrap2 __import3 __import4 __import5 __import6 __attest_file_exists1 __openpgp_record_complete1 __attest_signer_pinned2 __bootstrap1 __environment_profile_valid1 __environment_init0 __environment_cache0 __phases_lift1 __init0 __dump0 __batch1 __import1 __help_manual_part1 __help_env1 __setintp2 __getintp1 __unsetintp1 __help_intp1 __help_intp2 __key_name_valid1 __base_element_exists1 __key_record_exists2 __manifest_named1 __manifest_entries_hashable1 __manifest_readable1 __manifest_base_exists1 __manifest_tree_matches2 __openpgp_keyid_valid1 __openpgp_import2 __openpgp_collect1 __openvpn_start0 __openvpn_start1 __openvpn_stop1 __openvpn_list1 __openvpn_add2 __openvpn_help0 __provenance_serial0 __provenance_add2 __provenance_add3 __provenance_add4 __provenance_add5 __provenance_add6 __provenance_bundle_readable1 __provenance_receipt5 __provenance_receipt_same3 __provenance_id_valid1 __provenance_import_place2 __provenance_list0 __session_disconnect1 __session_stop1 __session_show0 __session_start0 __session_start1 __session_save0 __session_help0 __session_exists1 __session_conflicts2 __interface_check1 __stop1 __start1 __start0 __wireguard_start0 __wireguard_start1 __wireguard_stop1 __wireguard_list1 __wireguard_add2 __wireguard_help0   ___collect0 ___export_pair4 ___restore_v16 ___bundle2 ___seal2 ___seal_verify2 ___extract2 ___import_bootstrap5 ___import_bootstrap6 ___import7 ___attest2 ___attest_verify2 ___bootstrap2 ___environment_init1 ___environment_refresh0 ___init1 ___dumpenv1 ___dump1 ___batch0 ___sync0 ___list0 ___help_manual0 ___environment_inspect0 ___inspect0 ___key_import3 ___manifest2 ___manifest_attest2 ___manifest_verify3 ___manifest_match2 ___openpgp_add2 ___openpgp_add3 ___openpgp_dump0 ___openpgp_collect0 ___openvpn_create1 ___openvpn_stop0 ___openvpn_inspect0 ___openvpn_clean0 ___openvpn_dump0 ___phases_sync1 ___phases_sync0 ___provenance_add7 ___provenance_import2 ___provenance_dump0 ___session_stop0 ___session_switch1 ___session_switch2 ___session_dump0 ___session_inspect0 ___session_prepare3 ___stop0 ___validate0 ___wireguard_create1 ___wireguard_inspect0 ___wireguard_stop0 ___wireguard_clean0 ___wireguard_clean1 ___wireguard_dump0"
# Function-to-module mapping (format: "func:module.sh func:module.sh ...")
# Used by process_arguments() for deterministic module loading
FUNCTION_MODULES="___collect0:archive.sh _wireguard_collect0:archive.sh _openvpn_collect0:archive.sh __export3:archive.sh __export2:archive.sh __export_redacted2:archive.sh __export_full2:archive.sh __export_minimized2:archive.sh __export_pair3:archive.sh _export_fresh1:archive.sh ___export_pair4:archive.sh _dump_header1:archive.sh __dump_readable1:archive.sh __archive_key_pinned0:archive.sh __restore1:archive.sh __restore2:archive.sh __restore_v12:archive.sh __restore_v13:archive.sh __restore_v14:archive.sh __restore_v15:archive.sh ___restore_v16:archive.sh _restore_prune2:archive.sh __restore3:archive.sh __restore_serial_admissible3:archive.sh __restore_base_exists1:archive.sh __restore_replay2:archive.sh __filter2:archive.sh __filter_default2:archive.sh __filter3:archive.sh __filter_redacted2:archive.sh __filter_full2:archive.sh __filter_minimized2:archive.sh _filter_write3:archive.sh ___bundle2:archive.sh __collection_readable1:archive.sh __archiver_set0:archive.sh __bundle_archive_absolute1:archive.sh __bundle_manifest_beside1:archive.sh __bundle_collection_inside1:archive.sh _bundle_pack2:archive.sh ___seal2:archive.sh __bundle_readable1:archive.sh __seal_absent1:archive.sh __attest_absent1:archive.sh _seal_write2:archive.sh ___seal_verify2:archive.sh __seal_present1:archive.sh __seal_matches2:archive.sh __incoming_clear1:archive.sh _incoming_remove1:archive.sh ___extract2:archive.sh __extractor_set0:archive.sh __extract_destination_absolute1:archive.sh __extract_destination_empty1:archive.sh _extract_unpack2:archive.sh __import2:archive.sh __import_bootstrap2:archive.sh ___import_bootstrap5:archive.sh ___import_bootstrap6:archive.sh __import3:archive.sh __import4:archive.sh __import5:archive.sh __import6:archive.sh ___import7:archive.sh ___attest2:attest.sh __attest_file_exists1:attest.sh __openpgp_record_complete1:attest.sh _attest_sign2:attest.sh ___attest_verify2:attest.sh __attest_signer_pinned2:attest.sh __bootstrap1:database.sh ___bootstrap2:database.sh _lift1:database.sh _database_init0:database.sh __environment_profile_valid1:database.sh __environment_init0:database.sh ___environment_init1:database.sh _profile_show0:database.sh _environment_install1:database.sh ___environment_refresh0:database.sh __environment_cache0:database.sh _environment_cache1:database.sh _lift3:database.sh __phases_lift1:database.sh ___init1:database.sh __init0:database.sh _setenv2:database.sh _getenv1:database.sh _unsetenv1:database.sh ___dumpenv1:database.sh __dump0:database.sh ___dump1:database.sh ___batch0:database.sh __batch1:database.sh _batch2:database.sh _printenv0:database.sh ___sync0:database.sh _version_sync0:database.sh _version0:database.sh __import1:database.sh ___list0:database.sh _link2:database.sh _remove1:database.sh _help0:help.sh _help1:help.sh _help_environment0:help.sh _help_environment1:help.sh _help_environment2:help.sh _help_profile0:help.sh _help_profile1:help.sh _help_phases0:help.sh _help_phases1:help.sh _help2:help.sh _help3:help.sh _help4:help.sh _help5:help.sh _help6:help.sh ___help_manual0:help.sh _help_manual_title0:help.sh __help_manual_part1:help.sh _help_manual_part_print1:help.sh _help_manual_commands0:help.sh _help_manual_environment0:help.sh _complete0:help.sh _complete1:help.sh _complete2:help.sh _complete3:help.sh _complete4:help.sh _complete5:help.sh _complete6:help.sh _complete7:help.sh _complete8:help.sh _complete9:help.sh _help_env0:helpenv.sh __help_env1:helpenv.sh _help_env2:helpenv.sh _database_enumerate0:inspect.sh ___environment_inspect0:inspect.sh _system_inspect0:inspect.sh _logs_inspect0:inspect.sh _phases_inspect0:inspect.sh _summary_inspect0:inspect.sh _prologue_inspect0:inspect.sh ___inspect0:inspect.sh __setintp2:intp.sh __getintp1:intp.sh __unsetintp1:intp.sh __help_intp1:intp.sh __help_intp2:intp.sh __key_name_valid1:keys.sh ___key_import3:keys.sh __base_element_exists1:keys.sh _key_import_copy3:keys.sh _key_collect_files2:keys.sh __key_record_exists2:keys.sh ___manifest2:manifest.sh __manifest_named1:manifest.sh __manifest_entries_hashable1:manifest.sh _manifest_write2:manifest.sh ___manifest_attest2:manifest.sh ___manifest_verify3:manifest.sh ___manifest_match2:manifest.sh __manifest_readable1:manifest.sh __manifest_base_exists1:manifest.sh __manifest_tree_matches2:manifest.sh ___openpgp_add2:openpgp.sh ___openpgp_add3:openpgp.sh __openpgp_keyid_valid1:openpgp.sh _openpgp_record2:openpgp.sh _openpgp_record3:openpgp.sh _openpgp_prerequisites0:openpgp.sh ___openpgp_dump0:openpgp.sh __openpgp_import2:openpgp.sh ___openpgp_collect0:openpgp.sh __openpgp_collect1:openpgp.sh __openvpn_start0:openvpn.sh __openvpn_start1:openvpn.sh ___openvpn_create1:openvpn.sh _openvpn_patch2:openvpn.sh _openvpn_configure1:openvpn.sh _openvpn_connect1:openvpn.sh ___openvpn_stop0:openvpn.sh __openvpn_stop1:openvpn.sh _openvpn_disconnect1:openvpn.sh _openvpn_patch1:openvpn.sh ___openvpn_inspect0:openvpn.sh _openvpn_enumerate0:openvpn.sh _openvpn_import1:openvpn.sh _openvpn_list0:openvpn.sh __openvpn_list1:openvpn.sh _openvpn_group_list1:openvpn.sh _openvpn_add1:openvpn.sh __openvpn_add2:openvpn.sh _openvpn_add3:openvpn.sh _openvpn_link2:openvpn.sh _openvpn_remove1:openvpn.sh _openvpn_remove2:openvpn.sh _openvpn_validate0:openvpn.sh ___openvpn_clean0:openvpn.sh _openvpn_info1:openvpn.sh ___openvpn_dump0:openvpn.sh __openvpn_help0:openvpn.sh _phases_copy0:phase.sh ___phases_sync1:phase.sh ___phases_sync0:phase.sh __provenance_serial0:provenance.sh _provenance_serial1:provenance.sh __provenance_add2:provenance.sh __provenance_add3:provenance.sh __provenance_add4:provenance.sh __provenance_add5:provenance.sh __provenance_add6:provenance.sh ___provenance_add7:provenance.sh __provenance_bundle_readable1:provenance.sh __provenance_receipt5:provenance.sh __provenance_receipt_same3:provenance.sh _provenance_file5:provenance.sh ___provenance_import2:provenance.sh __provenance_id_valid1:provenance.sh __provenance_import_place2:provenance.sh _provenance_import_copy2:provenance.sh ___provenance_dump0:provenance.sh _provenance_collect0:provenance.sh __provenance_list0:provenance.sh _provenance_list1:provenance.sh __session_disconnect1:session.sh ___session_stop0:session.sh __session_stop1:session.sh _status0:session.sh _session_list0:session.sh __session_show0:session.sh _session_show1:session.sh _session_remove1:session.sh __session_start0:session.sh __session_start1:session.sh ___session_switch1:session.sh ___session_switch2:session.sh _session_connect1:session.sh __session_save0:session.sh _session_save1:session.sh _session_clean0:session.sh _session_refresh0:session.sh _session_validate0:session.sh ___session_dump0:session.sh __session_help0:session.sh ___session_inspect0:session.sh _session_enumerate0:session.sh _session_describe0:session.sh _session_create1:session.sh __session_exists1:session.sh __session_conflicts2:session.sh _interface_destroy1:session.sh __interface_check1:session.sh ___session_prepare3:session.sh _session_populate3:session.sh ___stop0:session.sh __stop1:session.sh __start1:session.sh __start0:session.sh _logs_validate0:validate.sh _logs_clean0:validate.sh _phases_validate0:validate.sh _database_validate0:validate.sh _binaries_validate0:validate.sh _network_validate0:validate.sh _permissions_validate0:validate.sh _environment_validate0:validate.sh _install_validate0:validate.sh _version_validate0:validate.sh _sudo_validate0:validate.sh ___validate0:validate.sh __wireguard_start0:wireguard.sh __wireguard_start1:wireguard.sh ___wireguard_create1:wireguard.sh _wireguard_patch2:wireguard.sh _wireguard_configure1:wireguard.sh _wireguard_connect1:wireguard.sh _wireguard_disconnect1:wireguard.sh ___wireguard_inspect0:wireguard.sh _wireguard_enumerate0:wireguard.sh ___wireguard_stop0:wireguard.sh __wireguard_stop1:wireguard.sh _wireguard_import1:wireguard.sh _wireguard_list0:wireguard.sh __wireguard_list1:wireguard.sh _wireguard_category_list1:wireguard.sh _wireguard_add1:wireguard.sh __wireguard_add2:wireguard.sh _wireguard_add3:wireguard.sh _wireguard_link2:wireguard.sh _wireguard_remove1:wireguard.sh _wireguard_remove2:wireguard.sh _wireguard_validate0:wireguard.sh ___wireguard_clean0:wireguard.sh ___wireguard_clean1:wireguard.sh _wireguard_patch1:wireguard.sh _wireguard_info1:wireguard.sh ___wireguard_dump0:wireguard.sh __wireguard_help0:wireguard.sh"
# === END AUTO-GENERATED ===
#
# vpn-switch - Manage and initiate VPN connections
# Version 2.0 - Combinator-based architecture
#
# POSIX shell compliant (tested on FreeBSD sh)
#

set -e  # Exit on error
set -u  # Exit on undefined variable

#-----------------------------------------------------------------------------
# Variables are never implicit (docs/ARCHITECTURE.md)
#-----------------------------------------------------------------------------
# A variable the code reads is set. An unset variable is not a chance to
# invent a value: it is a critical error, and the program stops and names
# it. No line of this program reads a variable with a fallback -- there is
# no ${NAME:-value}, ${NAME-value}, ${NAME:=value} or ${NAME=value}; the
# architecture suite holds every shell file against it.
#
#   variable_is_set <NAME>      true when NAME is set (empty counts as set)
#   variable_require <NAME>...  every NAME is set, or the program stops
#   optional_get_or_else <NAME> <default>
#                               prints the value of NAME, or <default> when
#                               NAME is set and empty; an unset NAME stops
#                               the program. Empty is a value a variable may
#                               carry; unset is an error.
#
# The environment is built in one place per kind:
#   context   what a call hands to its children (VPN_SWITCH_CONTEXT_VARIABLES):
#             the first process builds it from the caller's shell
#             (context_enter), every child receives all of it
#             (context_arguments) and builds nothing
#   settings  what template/environment declares and the database carries:
#             a database that lacks a variable of its profile stops the call
#             (environment_complete)
#   platform  the commands of template/platform/<platform>.sh: every name of
#             template/platform/VARIABLES is set once the file is read
#             (platform_complete)
variable_is_set() { eval "test \"\${$1+set}\" = set"; }

variable_alarm() {
  printf '%s\n' "" \
    "vpn-switch: CRITICAL: variable $1 is not set." \
    "vpn-switch: $2" \
    "vpn-switch: The run stops here; nothing is assumed in its place." "" >&2
  exit 70
}

variable_require() {
  local name
  for name in "$@"; do
    variable_is_set "$name" || variable_alarm "$name" "It belongs to the environment every process of a call receives."
  done
}

optional_get_or_else() {
  variable_is_set "$1" || variable_alarm "$1" "optional_get_or_else answers for an empty variable, never for an unset one."
  if eval "test -n \"\$$1\""; then
    eval "printf '%s\n' \"\$$1\""
  else
    printf '%s\n' "$2"
  fi
}

# The context: every name a call hands to its children. The dump format and
# the directory table are constants of the program, not part of it.
VPN_SWITCH_CONTEXT_VARIABLES="LOG_FILE TERM VPN_SWITCH_CONTEXT_SCRIPT VPN_SWITCH_CONTEXT_BOOTSTRAPPED VPN_SWITCH_CONTEXT_EXIT_BITS VPN_SWITCH_CONTEXT_COMMAND VPN_SWITCH_CONTEXT_CALL VPN_SWITCH_CONTEXT_CONNECT VPN_SWITCH_CONTEXT_DISCONNECT VPN_SWITCH_CONTEXT_INSPECT VPN_SWITCH_CACHE_ENV_ARGS VPN_SWITCH_TRACE_FILE VPN_SWITCH_TRACE_DEPTH VPN_SWITCH_BATCH_KEEP_GOING VPN_SWITCH_ARCHIVE_BASE VPN_SWITCH_BASE VPN_SWITCH_ROOT VPN_SWITCH_PREFIX VPN_SWITCH_LIBDIR VPN_SWITCH_TEMPLATE_DIR VPN_SWITCH_PLATFORM"

# context_initial <NAME> <value> -- one line of context_enter: the caller's
# shell is the one place that is not isolated, so here, and only here, a name
# the caller did not set receives the value the context starts with.
context_initial() { variable_is_set "$1" || eval "$1=\$2"; }

# context_enter -- the first process of a call builds the context from the
# caller's shell. Children never run it: they receive every name.
context_enter() {
  context_initial LOG_FILE /dev/null
  context_initial TERM ''
  variable_is_set VPN_SWITCH_CONTEXT_SCRIPT || VPN_SWITCH_CONTEXT_SCRIPT=$(readlink -f "$0" 2>>"$LOG_FILE" || realpath "$0" 2>>"$LOG_FILE" || echo "$0")
  VPN_SWITCH_CONTEXT_BOOTSTRAPPED=''
  context_initial VPN_SWITCH_CONTEXT_EXIT_BITS 0
  context_initial VPN_SWITCH_CONTEXT_COMMAND ''
  context_initial VPN_SWITCH_CONTEXT_CALL ''
  context_initial VPN_SWITCH_CONTEXT_CONNECT ''
  context_initial VPN_SWITCH_CONTEXT_DISCONNECT ''
  context_initial VPN_SWITCH_CONTEXT_INSPECT ''
  context_initial VPN_SWITCH_CACHE_ENV_ARGS ''
  context_initial VPN_SWITCH_TRACE_FILE ''
  context_initial VPN_SWITCH_TRACE_DEPTH 0
  context_initial VPN_SWITCH_BATCH_KEEP_GOING 0
  context_initial VPN_SWITCH_ARCHIVE_BASE ''
  # The per-user database is where a call without a named base works.
  if ! variable_is_set VPN_SWITCH_BASE; then
    variable_is_set HOME || variable_alarm HOME "Without VPN_SWITCH_BASE the database is \$HOME/.vpn-switch/db; name one of the two."
    VPN_SWITCH_BASE="$HOME/.vpn-switch/db"
  fi
  # The root above the database: import unpacks a bundle under <root>/incoming/
  variable_is_set VPN_SWITCH_ROOT || VPN_SWITCH_ROOT=$(dirname "$VPN_SWITCH_BASE")
  # The installation prefix: none in a checkout; the installer writes its
  # PREFIX into the next line.
  context_initial VPN_SWITCH_PREFIX ''
  # Library directory: the program files (include/, template/). Under the
  # prefix when installed, beside the script in a checkout.
  if ! variable_is_set VPN_SWITCH_LIBDIR; then
    if [ -n "$VPN_SWITCH_PREFIX" ]; then
      VPN_SWITCH_LIBDIR=$VPN_SWITCH_PREFIX/lib/vpn-switch
    else
      VPN_SWITCH_LIBDIR=$(dirname "$VPN_SWITCH_CONTEXT_SCRIPT")
    fi
  fi
  context_initial VPN_SWITCH_TEMPLATE_DIR "$VPN_SWITCH_LIBDIR/template"
  context_initial VPN_SWITCH_PLATFORM default
}

# context_arguments -- the whole context as NAME="$NAME" words for env(1):
# what the re-exec of the first process and every run_env hand on.
context_arguments() {
  local name words=""
  for name in $VPN_SWITCH_CONTEXT_VARIABLES; do
    words="$words $name=\"\$$name\""
  done
  printf '%s\n' "$words"
}

# A process that is handed the mark of a built context builds nothing and
# must have received every name; the first process of a call builds it.
if variable_is_set VPN_SWITCH_CONTEXT_BOOTSTRAPPED && [ -n "$VPN_SWITCH_CONTEXT_BOOTSTRAPPED" ]; then
  variable_require $VPN_SWITCH_CONTEXT_VARIABLES
else
  context_enter
fi

# What every process derives from its base, never receives: a line may bind
# another base for the call it makes (bootstrap's init), and the layered
# store follows the base.
VPN_SWITCH_ENV_DIR="$VPN_SWITCH_BASE/.env"

# Commands that can run without an initialized database
# These commands don't require VPN_SWITCH_BASE to exist
# Used by main() to bypass database existence check
COMMANDS_WITHOUT_DATABASE="help bootstrap init log error fail complete import"	# import: into a database that is not there (import bootstrap)

# The dump format this vpn-switch writes and restores (the '# Version:' header)
VPN_SWITCH_FORMAT=1

# Directory configuration for database initialization and validation
# Format: path:mode:exec_flag:content_policy (newline separated)
#   - path: relative to $VPN_SWITCH_BASE
#   - mode: octal permissions (0700, 0755)
#   - exec_flag: "exec" (scripts must execute) or "noexec" (safe for noexec mount)
#   - content_policy: "exclusive" (must be empty) or "operational" (allows existing content)
#
# Directories marked "exec" require script execution capability (tested during init).
# Directories marked "exclusive" must be empty on first init (security requirement).
# Directories marked "operational" allow existing content (idempotent re-init).
# Pre-existing directories must match mode and exec requirements.
# Managed directories (.env, .include) use operational for idempotent bootstrap/init.
#
VPN_SWITCH_INIT_DIR_CONFIG=".session:0700:exec:operational
.tmp:0750:noexec:operational
.tmp/batch-exits:0750:noexec:operational
.log:0750:noexec:operational
.env:0700:noexec:operational
.env/default:0700:noexec:operational
.env/local:0700:noexec:operational
.include:0700:exec:operational
.include/phase:0700:exec:operational
session:0750:noexec:operational
wireguard:0700:noexec:operational
openvpn:0700:noexec:operational
openpgp:0700:noexec:operational
provenance:0700:noexec:operational
export:0700:noexec:operational"

#-----------------------------------------------------------------------------
# Platform Configuration
#-----------------------------------------------------------------------------

# Load platform-specific command definitions. VPN_SWITCH_PLATFORM names the
# platform (freebsd, linux, alpine, openbsd); 'default' is the symlink
# template/platform/default, which the installer points at the system's.
#
# Determine platform file path
if [ "$VPN_SWITCH_PLATFORM" = "default" ]; then
  # Use 'default' symlink (no .sh extension)
  PLATFORM_FILE="$VPN_SWITCH_TEMPLATE_DIR/platform/default"
else
  # User-specified platform (with .sh extension)
  PLATFORM_FILE="$VPN_SWITCH_TEMPLATE_DIR/platform/$VPN_SWITCH_PLATFORM.sh"
fi

if [ -f "$PLATFORM_FILE" ]; then
  . "$PLATFORM_FILE"
elif [ "$VPN_SWITCH_PLATFORM" = "default" ]; then
  # Default platform file missing - this is a critical error
  echo "ERROR: Default platform symlink not found: $PLATFORM_FILE" >&2
  echo "This indicates a broken installation. Please reinstall vpn-switch." >&2
  exit 1
else
  # User-specified platform not found - show available platforms
  echo "ERROR: Platform file not found: $PLATFORM_FILE" >&2
  echo "Available platforms:" >&2
  ls -1 "$VPN_SWITCH_TEMPLATE_DIR/platform/"*.sh 2>/dev/null | \
    sed 's|.*/||; s|\.sh$||' >&2 || echo "  (none found - check installation)" >&2
  exit 1
fi

# platform_complete -- every platform variable is set: the file
# template/platform/VARIABLES names them, one per line, and a platform file
# that leaves one out stops the program before a command is built from an
# empty word.
platform_complete() {
  local name
  while IFS= read -r name; do
    variable_is_set "$name" || variable_alarm "$name" "The platform file $PLATFORM_FILE does not set it; template/platform/VARIABLES names what every platform sets."
  done < "$VPN_SWITCH_TEMPLATE_DIR/platform/VARIABLES"
}
platform_complete

#-----------------------------------------------------------------------------
# Debugging - Trace Support
#-----------------------------------------------------------------------------

# trace_log - Log message with depth visualization to trace file
#
# Args: $1 - marker (>, <, |, =)
#       $2 - caller (function name or context)
#       $3+ - message to log
#
# Markers:
#   >  - Before interpreter call (subprocess entry)
#   <  - After interpreter call (subprocess exit)
#   |  - Informational message
#   =  - Separator line
#
# Depth visualization:
#   Uses VPN_SWITCH_TRACE_DEPTH to indent output with "> " prefix
#   Example: ">  >  | func: message" (depth 2)
#
# Only logs if VPN_SWITCH_TRACE_FILE is set.
# Always returns success to avoid breaking pipelines.
#

#-----------------------------------------------------------------------------
# The engine, then every module. VPN_SWITCH_INCLUDES is data (the template
# names the modules, and a start without an environment reads the list from
# the template itself -- there is no second list here); the engine is never
# lazy-loaded, the modules are preloaded so a helper of one module serves
# the anchors of another.
#-----------------------------------------------------------------------------
. "$VPN_SWITCH_LIBDIR/include/engine.sh"
variable_is_set VPN_SWITCH_INCLUDES || IFS= read -r VPN_SWITCH_INCLUDES < "$VPN_SWITCH_TEMPLATE_DIR/environment/VPN_SWITCH_INCLUDES"
for _m in $VPN_SWITCH_INCLUDES; do
  . "$VPN_SWITCH_LIBDIR/include/$_m"
done
unset _m

if [ "${0##*/}" = "vpn-switch.sh" ] || [ "${0##*/}" = "vpn-switch" ]; then
  # Bootstrap: Load environment from .env files exactly once
  # This happens at the top level, before main() is called
  if [ -z "$VPN_SWITCH_CONTEXT_BOOTSTRAPPED" ]; then
    # The first process of a call: build the environment and re-exec into it.

    # A trace file named by the caller without a directory lies under BASE/.trace/
    case "$VPN_SWITCH_TRACE_FILE" in
      ''|/*) ;;
      *) VPN_SWITCH_TRACE_FILE="$VPN_SWITCH_BASE/.trace/$VPN_SWITCH_TRACE_FILE" ;;
    esac

    # The settings: the database's, complete for its profile
    # (environment_complete stops a call on a database that lacks a
    # variable) -- or the template's, where there is no database
    environment_complete "$@"
    env_args=$(build_env_args)

    # Cache env args for performance (avoid rebuilding in subprocesses)
    if [ -z "$VPN_SWITCH_CACHE_ENV_ARGS" ]; then
      VPN_SWITCH_CACHE_ENV_ARGS="$env_args"
    fi

    # Re-exec with the settings and the whole context. The context comes
    # AFTER $env_args: VPN_SWITCH_BASE of the caller holds against a file
    # of that name in .env
    VPN_SWITCH_CONTEXT_BOOTSTRAPPED=1
    eval "exec env - $env_args $(context_arguments) \"\$VPN_SWITCH_CONTEXT_SCRIPT\" \"\$@\""
  fi

  # If we reach here, we're bootstrapped and environment is loaded
  main "$@"
fi
