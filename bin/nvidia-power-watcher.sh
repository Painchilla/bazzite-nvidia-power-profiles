#!/usr/bin/env bash
set -euo pipefail

SCRIPT="/var/local/bin/nvidia-power-profile.sh"
DEBOUNCE_SECONDS="${NVIDIA_WATCHER_DEBOUNCE_SECONDS:-2}"

# Initialen Zustand beim Start anwenden
"$SCRIPT" || true

last_profile=""
last_applied_epoch=0
saw_active_profile=0

apply_if_needed() {
  local profile="$1"
  local now_epoch
  now_epoch="$(date +%s)"

  if [[ "$profile" == "$last_profile" ]] && (( now_epoch - last_applied_epoch < DEBOUNCE_SECONDS )); then
    return 0
  fi

  last_profile="$profile"
  last_applied_epoch="$now_epoch"
  "$SCRIPT" "$profile" || true
}

dbus-monitor --system \
  "type='signal',sender='net.hadess.PowerProfiles',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged'" \
  | while IFS= read -r line; do
      if [[ "$line" == *'"ActiveProfile"'* ]]; then
        saw_active_profile=1
        continue
      fi

      if (( saw_active_profile == 1 )); then
        if [[ "$line" =~ (power-saver|balanced|performance) ]]; then
          profile="${BASH_REMATCH[1]}"
          saw_active_profile=0
          apply_if_needed "$profile"
          continue
        fi
        if [[ "$line" == *"signal sender="* ]]; then
          saw_active_profile=0
        fi
      fi
    done
