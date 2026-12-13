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
# vpn-switch-walkthrough.sh - Walk through command resolution chains
#
# This script demonstrates how vpn-switch commands resolve step-by-step
# from generic commands (like "start") down to terminal functions that
# output actual shell commands.
#
# Usage:
#   ./vpn-switch-walkthrough.sh [options] <command> [args...]
#
# Options:
#   --database <path>    VPN_SWITCH_BASE directory to use
#   --format <type>      Output format: tree, markdown (default: tree)
#   --depth <n>          Maximum depth to traverse (default: unlimited)
#   --help, -h           Show this help message
#
# Examples:
#   ./vpn-switch-walkthrough.sh --database ~/.local/vpn start
#   ./vpn-switch-walkthrough.sh --format markdown wireguard start wg0.conf
#   ./vpn-switch-walkthrough.sh --depth 2 stop

set -e


#-----------------------------------------------------------------------------
# Configuration
#-----------------------------------------------------------------------------

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VPN_SWITCH_SCRIPT="${SCRIPT_DIR}/vpn-switch.sh"

# Default options
DATABASE=""
FORMAT="tree"
MAX_DEPTH=""
COMMAND_ARGS=""

#-----------------------------------------------------------------------------
# Helper Functions
#-----------------------------------------------------------------------------

usage() {
  cat <<EOF
Usage: $0 [options] <command> [args...]

Walk through vpn-switch command resolution chains, showing how commands
resolve step-by-step from combinators to terminal functions.

Options:
  --database <path>    VPN_SWITCH_BASE directory to use (required)
  --format <type>      Output format: tree, markdown (default: tree)
  --depth <n>          Maximum depth to traverse (default: unlimited)
  --help, -h           Show this help message

Examples:
  $0 --database ~/.local/vpn start
  $0 --format markdown wireguard start wg0.conf
  $0 --depth 2 stop

Output:
  - tree:     Visual tree showing command resolution hierarchy
  - markdown: Detailed step-by-step documentation format

EOF
  exit 0
}

# is_terminal_function - Check if function is a terminal function
is_terminal_function() {
  local func="$1"
  echo "$TERMINAL_FUNCTIONS" | grep -qw "$func"
}

# is_combinator - Check if function is a combinator (double underscore)
is_combinator() {
  local func="$1"
  echo "$COMBINATOR_FUNCTIONS" | grep -qw "$func"
}

# is_batch_combinator - Check if function is a batch combinator (triple underscore)
is_batch_combinator() {
  local func="$1"
  echo "$BATCH_COMBINATOR_FUNCTIONS" | grep -qw "$func"
}

# resolve_command_to_function - Resolve command to function name using vpn-switch's logic
# This creates environment overrides for all interpreters set to cat, then
# executes vpn-switch to see what function gets called
resolve_command_to_function() {
  local cmd="$*"

  # Build environment with all combinator/batch interpreters set to cat
  # This prevents execution and shows us the resolution
  local env_overrides=""

  # Set combinator interpreters to cat
  for func in $COMBINATOR_FUNCTIONS; do
    local arity=$(extract_arity "$func")
    env_overrides="$env_overrides VPN_SWITCH_INTERPRETER_${func}=cat"
  done

  # Set batch combinator interpreters to cat
  for func in $BATCH_COMBINATOR_FUNCTIONS; do
    local arity=$(extract_arity "$func")
    env_overrides="$env_overrides VPN_SWITCH_INTERPRETER_${func}=cat"
  done

  # Execute and capture output
  local output=$(eval env VPN_SWITCH_BASE=\"\$DATABASE\" $env_overrides \"\$VPN_SWITCH_SCRIPT\" $cmd 2>&1)
  local status=$?

  # Output format: "status|function|output"
  # We parse the output to extract the function that was called
  # For now, return the raw output
  echo "$output"
}

# extract_arity - Get function arity from name
extract_arity() {
  local func="$1"
  # Function names end with a digit (the arity)
  echo "$func" | sed 's/.*\([0-9]\)$/\1/'
}

# is_vpn_switch_command - Check if line is a vpn-switch command
is_vpn_switch_command() {
  local line="$1"
  echo "$line" | grep -q '^"\$VPN_SWITCH_CONTEXT_SCRIPT"'
}

# extract_command_from_output - Extract command arguments from output
extract_command_from_output() {
  local line="$1"
  # Remove "$VPN_SWITCH_CONTEXT_SCRIPT" prefix (keep quotes in arguments)
  echo "$line" | sed 's/^"\$VPN_SWITCH_CONTEXT_SCRIPT" //'
}

#-----------------------------------------------------------------------------
# Tree Walking
#-----------------------------------------------------------------------------

# resolve_function - Resolve command arguments to function name
# Args: command arguments (e.g., "stop" or "wireguard stop")
# Output: function name (e.g., "___stop0" or "__wireguard_stop0")
# Returns: 0 if found, 1 if not found
resolve_function() {
  local args="$*"
  local arg_count=$#

  # Build function name base (concatenate with underscores)
  local base=$(echo "$args" | tr ' ' '_')

  # Try different arity values (arity 0 first, then increasing)
  # Arity is the number of arguments the function accepts, not the number of words in command
  # For command "stop" (1 word), try arity 0, 1, 2, ...
  # For command "wireguard stop" (2 words), try arity 0, 1, 2, ...
  local arity=0
  while [ $arity -le $((arg_count + 2)) ]; do
    local func_base="${base}${arity}"

    # Try different underscore prefixes (batch first, then combinator, then terminal)
    # This matches the resolution priority in vpn-switch.sh dispatch
    for func_name in "___${func_base}" "__${func_base}" "_${func_base}"; do
      # Check if this function exists in ANCHOR_FUNCTIONS
      if echo " $ANCHOR_FUNCTIONS " | grep -q " $func_name "; then
        echo "$func_name"
        return 0
      fi
    done

    arity=$((arity + 1))
  done

  return 1
}

# walk_command - Recursively walk command resolution
walk_command() {
  local depth="$1"
  shift
  local cmd="$*"

  # Check depth limit
  if [ -n "$MAX_DEPTH" ] && [ "$depth" -ge "$MAX_DEPTH" ]; then
    output_depth_limit "$depth" "$cmd"
    return 0
  fi

  # Resolve command to function name
  local func_name=$(resolve_function $cmd)

  if [ -z "$func_name" ]; then
    # Could not resolve - treat as terminal and stop recursion
    # This handles commands with complex quoting like log "message with spaces"
    echo "  $(printf '%*s' $((depth * 2)) '' | tr ' ' ' ')└─ TERMINAL (unresolved): $cmd"
    return 0
  fi

  # Check if this is a terminal function (single underscore) - no need to recurse
  case "$func_name" in
    _*)
      # Terminal function - don't recurse, just show it
      case "$func_name" in
        __*|___*) ;; # Not terminal, continue
        *)
          echo "  $(printf '%*s' $((depth * 2)) '' | tr ' ' ' ')└─ TERMINAL: $func_name ($cmd)"
          return 0
          ;;
      esac
      ;;
  esac

  # Strip underscores for interpreter variable naming
  local mangled=$(echo "$func_name" | sed 's/^_*//')

  # Set ONLY this specific function's interpreter to 'cat'
  env VPN_SWITCH_BASE="$DATABASE" "$VPN_SWITCH_SCRIPT" setenv "VPN_SWITCH_INTERPRETER_${mangled}" cat >/dev/null 2>&1

  # Execute and capture output
  local output=$(env VPN_SWITCH_BASE="$DATABASE" "$VPN_SWITCH_SCRIPT" $cmd 2>&1)
  local exit_status=$?

  # Immediately unset this interpreter (cleanup)
  env VPN_SWITCH_BASE="$DATABASE" "$VPN_SWITCH_SCRIPT" unsetenv "VPN_SWITCH_INTERPRETER_${mangled}" >/dev/null 2>&1

  # Analyze the output to determine what type of function this was
  # Count lines with VPN_SWITCH commands (excluding comments)
  local command_count=$(echo "$output" | grep -c '^"\$VPN_SWITCH_CONTEXT_SCRIPT"' || echo 0)

  if [ "$command_count" -gt 1 ]; then
    # This is a batch combinator - it output multiple vpn-switch commands
    output_batch_combinator_node "$depth" "$cmd" "$exit_status" "$output"

    # Recurse on each command (use temp file to preserve quotes)
    echo "$output" | while IFS= read -r line; do
      # Skip comments and empty lines
      case "$line" in
        \#*|"") continue ;;
        '"$VPN_SWITCH_CONTEXT_SCRIPT"'*)
          local next_cmd=$(extract_command_from_output "$line")
          # Write to temp file and source it to preserve quoting
          local tmp=$(mktemp)
          echo "walk_command $((depth + 1)) $next_cmd" > "$tmp"
          . "$tmp"
          rm -f "$tmp"
          ;;
      esac
    done

  elif [ "$command_count" -eq 1 ]; then
    # This is a combinator - it output a single vpn-switch command
    output_combinator_node "$depth" "$cmd" "$exit_status" "$output"

    # Recurse on the next command (use temp file to preserve quotes)
    local next_cmd=$(extract_command_from_output "$output")
    local tmp=$(mktemp)
    echo "walk_command $((depth + 1)) $next_cmd" > "$tmp"
    . "$tmp"
    rm -f "$tmp"

  else
    # This is a terminal function - it output actual shell commands
    output_terminal_node "$depth" "$cmd" "$exit_status" "$output"
  fi
}

#-----------------------------------------------------------------------------
# Output Formatting
#-----------------------------------------------------------------------------

# Tree format output functions
output_combinator_node() {
  local depth="$1" cmd="$2" status="$3" output="$4"
  local indent=$(printf '%*s' $((depth * 2)) '' | tr ' ' ' ')
  echo "${indent}├─ COMBINATOR: $cmd"
  echo "${indent}│  Exit: $status"
  echo "${indent}│  Next: $output"
}

output_batch_combinator_node() {
  local depth="$1" cmd="$2" status="$3" output="$4"
  local indent=$(printf '%*s' $((depth * 2)) '' | tr ' ' ' ')

  # Count commands (lines starting with "$VPN_SWITCH_CONTEXT_SCRIPT")
  local count=$(echo "$output" | grep -c '^"\$VPN_SWITCH_CONTEXT_SCRIPT"' || echo 0)

  echo "${indent}├─ BATCH COMBINATOR: $cmd"
  echo "${indent}│  Exit: $status"
  echo "${indent}│  Commands generated: $count"
}

output_terminal_node() {
  local depth="$1" cmd="$2" status="$3" output="$4"
  local indent=$(printf '%*s' $((depth * 2)) '' | tr ' ' ' ')

  # Count lines of output
  local line_count=$(echo "$output" | wc -l | tr -d ' ')

  echo "${indent}└─ TERMINAL: $cmd"
  echo "${indent}   Exit: $status"
  echo "${indent}   Output lines: $line_count"
}

output_depth_limit() {
  local depth="$1" cmd="$2"
  local indent=$(printf '%*s' $((depth * 2)) '' | tr ' ' ' ')
  echo "${indent}... (depth limit reached: $cmd)"
}

#-----------------------------------------------------------------------------
# Markdown Format Functions
#-----------------------------------------------------------------------------

# These functions execute commands with interpreters set to use markdown-formatter.sh
# The tee approach captures both formatted markdown (stdout) and raw output (file)

markdown_walk_command() {
  local depth="$1"
  shift
  local cmd="$*"

  # Check depth limit
  if [ -n "$MAX_DEPTH" ] && [ "$depth" -ge "$MAX_DEPTH" ]; then
    echo "*(Maximum depth reached)*"
    return 0
  fi

  # Resolve command to function name
  local func_name=$(resolve_function $cmd)

  if [ -z "$func_name" ]; then
    # Could not resolve - treat as terminal
    return 0
  fi

  # Check if this is a terminal function - show output but don't recurse
  local is_terminal=0
  case "$func_name" in
    _*)
      case "$func_name" in
        __*|___*) ;; # Not terminal, continue
        *)
          is_terminal=1  # Terminal function - execute and show, but don't recurse
          ;;
      esac
      ;;
  esac

  # Strip underscores for interpreter variable naming
  local mangled=$(echo "$func_name" | sed 's/^_*//')

  # Create temp file for tee (raw output for recursion)
  local raw_file=$(mktemp)

  # Determine formatter based on function type
  local heading_level=$((depth + 2))  # Start at ## for top level
  [ "$heading_level" -gt 6 ] && heading_level=6
  local heading=$(printf '#%.0s' $(seq 1 $heading_level))

  if is_batch_combinator "$func_name"; then
    # Batch combinator: use section formatter
    local interpreter="tee $raw_file | $SCRIPT_DIR/markdown-formatter.sh section depth=$heading_level title='Command: $cmd'"
  elif is_combinator "$func_name"; then
    # Combinator: use codeblock formatter
    local interpreter="tee $raw_file | $SCRIPT_DIR/markdown-formatter.sh codeblock lang=bash caption='$cmd ($func_name)'"
  else
    # Terminal function: use codeblock formatter
    local interpreter="tee $raw_file | $SCRIPT_DIR/markdown-formatter.sh codeblock lang=bash caption='Output: $cmd'"
  fi

  # Set interpreter with tee+formatter
  env VPN_SWITCH_BASE="$DATABASE" "$VPN_SWITCH_SCRIPT" setenv "VPN_SWITCH_INTERPRETER_${mangled}" "$interpreter" >/dev/null 2>&1

  # Execute command - formatted markdown flows to stdout, raw to file
  env VPN_SWITCH_BASE="$DATABASE" "$VPN_SWITCH_SCRIPT" $cmd 2>&1

  # Unset interpreter
  env VPN_SWITCH_BASE="$DATABASE" "$VPN_SWITCH_SCRIPT" unsetenv "VPN_SWITCH_INTERPRETER_${mangled}" >/dev/null 2>&1

  # Terminal functions: stop here (don't recurse)
  if [ "$is_terminal" -eq 1 ]; then
    rm -f "$raw_file"
    return 0
  fi

  # Read raw file for recursion (combinators and batch combinators only)
  local command_count=$(grep -c '^"\$VPN_SWITCH_CONTEXT_SCRIPT"' "$raw_file" 2>/dev/null || echo 0)

  if [ "$command_count" -gt 0 ]; then
    # Recurse on child commands (read file directly to avoid subshell)
    while IFS= read -r line; do
      case "$line" in
        '"$VPN_SWITCH_CONTEXT_SCRIPT"'*)
          local next_cmd=$(extract_command_from_output "$line")
          local tmp=$(mktemp)
          echo "markdown_walk_command $((depth + 1)) $next_cmd" > "$tmp"
          . "$tmp"
          rm -f "$tmp"
          ;;
      esac
    done < "$raw_file"
  fi

  # Cleanup
  rm -f "$raw_file"
}

#-----------------------------------------------------------------------------
# Main
#-----------------------------------------------------------------------------

# Parse arguments
while [ $# -gt 0 ]; do
  case "$1" in
    --database)
      DATABASE="$2"
      shift 2
      ;;
    --format)
      FORMAT="$2"
      shift 2
      ;;
    --depth)
      MAX_DEPTH="$2"
      shift 2
      ;;
    --help|-h)
      usage
      ;;
    *)
      # Remaining arguments are the command
      COMMAND_ARGS="$*"
      break
      ;;
  esac
done

# Validate arguments
if [ -z "$DATABASE" ]; then
  echo "Error: --database is required" >&2
  echo "Use --help for usage information" >&2
  exit 1
fi

if [ -z "$COMMAND_ARGS" ]; then
  echo "Error: No command specified" >&2
  echo "Use --help for usage information" >&2
  exit 1
fi

if [ ! -f "$VPN_SWITCH_SCRIPT" ]; then
  echo "Error: vpn-switch.sh not found at: $VPN_SWITCH_SCRIPT" >&2
  exit 1
fi

# Check metadata is populated
if [ -z "$TERMINAL_FUNCTIONS" ]; then
  echo "Error: Metadata not populated. Run: scripts/generate-metadata.sh --target vpn-switch-walkthrough.sh" >&2
  exit 1
fi

# Start walking
if [ "$FORMAT" = "markdown" ]; then
  # Markdown format: output clean markdown document
  echo "# vpn-switch Command Walkthrough"
  echo ""
  echo "**Command:** \`$COMMAND_ARGS\`"
  echo ""
  echo "**Database:** $DATABASE"
  echo ""

  markdown_walk_command 0 $COMMAND_ARGS

else
  # Tree format: output with headers
  echo "========================================="
  echo "vpn-switch Command Walkthrough"
  echo "========================================="
  echo "Database: $DATABASE"
  echo "Command: $COMMAND_ARGS"
  echo "Format: $FORMAT"
  echo ""

  walk_command 0 $COMMAND_ARGS

  echo ""
  echo "========================================="
  echo "Walkthrough complete"
  echo "========================================="
fi
