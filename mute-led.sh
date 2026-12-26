#!/usr/bin/env bash
set -euo pipefail

rule_file=/etc/udev/rules.d/99-thinkpad-mute-led.rules
trigger=/sys/class/leds/platform::mute/trigger
rule='ACTION=="add", SUBSYSTEM=="leds", KERNEL=="platform::mute", ATTR{trigger}="audio-mute"'

if [[ $# != 1 || ( $1 != install && $1 != remove ) ]]; then
    echo "Usage: sudo $0 install|remove" >&2
    exit 2
fi
if (( EUID != 0 )); then
    echo "Root privileges required. Run sudo $0 $1" >&2
    exit 1
fi

# Only manage regular files that match the built-in rule byte for byte.
matches_rule() {
    [[ -f $rule_file && ! -L $rule_file ]] &&
        printf '%s\n' "$rule" | cmp -s - "$rule_file"
}

if [[ -e $rule_file || -L $rule_file ]] && ! matches_rule; then
    echo "Leaving $rule_file unchanged. It is not a regular file with the expected contents." >&2
    exit 1
fi

if [[ $1 == install ]]; then
    printf '%s\n' "$rule" | install -m 0644 /dev/stdin "$rule_file"
    echo "Installed the rule at $rule_file"
    udevadm control --reload-rules
    if [[ -e $trigger ]]; then
        echo audio-mute > "$trigger"
        echo "The F1 LED now follows the speaker mute state."
    else
        echo "The F1 LED is currently unavailable. The rule will apply when the device is detected."
    fi
else
    rm -f -- "$rule_file"
    udevadm control --reload-rules
    echo "Rule removed. The current trigger remains active until reboot."
fi
