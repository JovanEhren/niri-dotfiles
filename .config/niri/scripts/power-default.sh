#!/bin/bash
# Set the power profile to power-saver at login and after every resume from sleep.
PROFILE=power-saver

set_profile() {
    busctl set-property org.freedesktop.UPower.PowerProfiles /org/freedesktop/UPower/PowerProfiles \
        org.freedesktop.UPower.PowerProfiles ActiveProfile s "$PROFILE"
}

set_profile
# logind emits PrepareForSleep(false) when the system wakes up.
gdbus monitor --system --dest org.freedesktop.login1 --object-path /org/freedesktop/login1 2>/dev/null |
while read -r line; do
    case "$line" in *PrepareForSleep\ \(false*) sleep 2; set_profile ;; esac
done
