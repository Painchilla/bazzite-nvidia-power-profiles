#!/usr/bin/env bash
set -euo pipefail

SCRIPT="/var/local/bin/nvidia-power-profile.sh"

extract_profile() {
  local line="$1"
  if [[ "$line" =~ \"ActiveProfile\" ]] || [[ "$line" =~ ActiveProfile ]]; then
    if [[ "$line" =~ (power-saver|balanced|performance) ]]; then
      printf '%s\n' "${BASH_REMATCH[1]}"
    fi
  fi
}

# Initialen Zustand beim Start anwenden
"$SCRIPT" || true

# Auf Änderungen von power-profiles-daemon auf dem System-Bus lauschen
dbus-monitor --system \
  "type='signal',sender='net.hadess.PowerProfiles',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged'" \
  | while IFS= read -r line; do
      profile="$(extract_profile "$line" || true)"
      if [ -n "$profile" ]; then
        "$SCRIPT" "$profile" || true
      fi
    done
