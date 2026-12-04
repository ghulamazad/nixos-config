
#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
    echo "Usage: bt-device.sh <pair|connect|disconnect|forget> <MAC>" >&2
    exit 2
}

action="${1:-}"
address="${2:-}"

case "$action" in
    pair|connect|disconnect|forget) ;;
    *) usage ;;
esac

[[ "$address" =~ ^([[:xdigit:]]{2}:){5}[[:xdigit:]]{2}$ ]] || usage

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

run() {
    local seconds="$1"
    shift

    local output rc
    if output="$(timeout "${seconds}s" bluetoothctl "$@" 2>&1)"; then
        rc=0
    else
        rc=$?
    fi

    if [[ "$output" == *AlreadyExists* || "$output" == *AlreadyConnected* ]]; then
        return 0
    fi

    if (( rc != 0 )) ||
       [[ "$output" == *Failed* || "$output" == *Error* || "$output" == *error* ]]; then
        local detail
        detail="$(printf '%s\n' "$output" |
            grep -Ei 'failed|error' | tail -n 1 || true)"

        [[ -n "$detail" ]] || detail="$(printf '%s\n' "$output" | tail -n 1)"
        printf '%s\n' "${detail:-bluetoothctl command failed (exit ${rc})}" >&2
        return 1
    fi
}

power_on() {
    "$script_dir/bt-power.sh" on
}

case "$action" in
    pair)
        power_on
        run 60 pair "$address"
        run 10 trust "$address"
        run 20 connect "$address"
        ;;

    connect)
        power_on
        run 10 trust "$address"
        run 20 connect "$address"
        ;;

    disconnect)
        run 10 disconnect "$address"
        ;;

    forget)
        power_on
        timeout 10s bluetoothctl disconnect "$address" >/dev/null 2>&1 || true
        run 10 remove "$address"
        ;;
esac

