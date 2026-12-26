# ThinkPad X9-15 Gen 1 speaker mute LED

This Linux workaround makes the F1 LED follow the speaker mute state. It leaves
the F4 microphone LED and your audio settings unchanged.

On the affected ThinkPad X9-15 Gen 1 running Arch Linux, the F1 LED had no
active trigger (`[none]`). Selecting `audio-mute` restored the LED. The udev
rule repeats that selection whenever the kernel registers the LED, including
at boot.

## Check compatibility

Run the following command as a regular user.

```sh
cat /sys/class/leds/platform::mute/trigger
```

Brackets mark the active trigger. If you see `[none]` and `audio-mute` is
listed, this workaround applies. If the file is missing or the list lacks
`audio-mute`, the rule cannot enable the trigger. If you already see
`[audio-mute]`, press F1 to check whether the LED follows the mute state.

## Install

The script requires Bash, udev, and root privileges. Run it from the project
directory.

```sh
sudo ./mute-led.sh install
```

The script writes its built-in rule to
`/etc/udev/rules.d/99-thinkpad-mute-led.rules`, reloads udev rules, and
selects `audio-mute` immediately if the LED is available. You can run the
script on its own. The repository also includes a copy of the rule in
[99-thinkpad-mute-led.rules](99-thinkpad-mute-led.rules).

## Verify

Press F1 to mute the speakers. The LED should light up. Press F1 again to
unmute them and check that the LED turns off.

After rebooting, repeat the test and confirm that the following command
prints `[audio-mute]`.

```sh
grep -o '\[audio-mute\]' /sys/class/leds/platform::mute/trigger
```

## Uninstall

```sh
sudo ./mute-led.sh remove
```

Removal deletes the rule and reloads udev. The current trigger stays active
until the LED is registered again, usually at the next boot.

Both commands leave the rule path untouched if it is a symbolic link or
contains a different rule. Inspect the existing file before making changes.
