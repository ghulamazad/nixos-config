
#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
    echo "Usage: bt-power.sh <on|off>" >&2
    exit 2
}

action="${1:-}"
[[ "$action" == "on" || "$action" == "off" ]] || usage

if [[ "$action" == "on" ]]; then
    if command -v rfkill >/dev/null 2>&1 &&
       rfkill list bluetooth 2>/dev/null | grep -q "Soft blocked: yes"; then
        pkexec rfkill unblock bluetooth
    fi
fi

output=""
if ! output="$(timeout 8s bluetoothctl power "$action" 2>&1)"; then
    printf '%s\n' "${output:-Bluetooth power command failed}" >&2
    exit 1
fi

if [[ "$output" == *Failed* || "$output" == *Error* ]]; then
    printf '%s\n' "$output" >&2
    exit 1
fi

