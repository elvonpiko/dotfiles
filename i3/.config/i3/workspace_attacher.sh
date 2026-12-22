#!/usr/bin/env bash
# Focus the workspace for a role, or launch a new instance of it.
# Usage:
#   workspace_attacher.sh focus WORKSPACE ROLE
#   workspace_attacher.sh launch ROLE

set -euo pipefail

export PATH="${HOME}/.local/bin:${PATH}"

here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
# shellcheck disable=SC1091
source "${here}/roles.conf"
if [[ -f "${here}/roles.local.conf" ]]; then
    # shellcheck disable=SC1091
    source "${here}/roles.local.conf"
fi

usage() {
    echo "usage: workspace_attacher.sh focus WORKSPACE ROLE | launch ROLE" >&2
    exit 1
}

[[ $# -ge 1 ]] || usage
mode=$1
shift

case "$mode" in
    focus)
        [[ $# -eq 2 ]] || usage
        ws=$1
        role=$2
        ;;
    launch)
        [[ $# -eq 1 ]] || usage
        role=$1
        ;;
    *)
        usage
        ;;
esac

if [[ -z "${role_cmd[$role]+x}" || -z "${role_class[$role]+x}" ]]; then
    if command -v notify-send >/dev/null 2>&1; then
        notify-send "i3" "Unknown role: ${role}. Edit ~/.config/i3/roles.conf"
    fi
    exit 0
fi

cmd=${role_cmd[$role]}
class=${role_class[$role]}

if [[ "$mode" == focus ]]; then
    i3-msg "workspace number ${ws}" >/dev/null
fi

if ! command -v "$cmd" >/dev/null 2>&1; then
    if command -v notify-send >/dev/null 2>&1; then
        notify-send "i3" "Not on PATH: ${cmd}. Set it in ~/.config/i3/roles.local.conf"
    fi
    exit 0
fi

if [[ "$mode" == launch ]]; then
    "$cmd" &
    exit 0
fi

mapfile -t ids < <(i3-msg -t get_tree | jq -r --arg class "$class" '
    [.. | objects
      | select(.window_properties.class? != null)
      | select((.window_properties.class | ascii_downcase) == ($class | ascii_downcase))
      | .id]
    | .[]
')

if [[ ${#ids[@]} -eq 0 ]]; then
    "$cmd" &
    exit 0
fi

for id in "${ids[@]}"; do
    i3-msg "[con_id=${id}] move to workspace number ${ws}" >/dev/null
done
i3-msg "[con_id=${ids[-1]}] focus" >/dev/null
