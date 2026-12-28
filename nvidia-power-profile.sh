#!/usr/bin/env bash
set -euo pipefail

NVIDIA_SMI="/usr/bin/nvidia-smi"
[ -x "$NVIDIA_SMI" ] || NVIDIA_SMI="$(command -v nvidia-smi)"

WATTS_POWER_SAVER="${NVIDIA_WATTS_POWER_SAVER:-175}"
WATTS_BALANCED="${NVIDIA_WATTS_BALANCED:-250}"
WATTS_PERFORMANCE="${NVIDIA_WATTS_PERFORMANCE:-300}"

PROFILE="${1:-}"
if [ -z "$PROFILE" ] && command -v powerprofilesctl >/dev/null 2>&1; then
  PROFILE="$(powerprofilesctl get 2>/dev/null || echo balanced)"
fi

case "$PROFILE" in
  power-saver) WATTS="$WATTS_POWER_SAVER" ;;
  balanced)    WATTS="$WATTS_BALANCED" ;;
  performance) WATTS="$WATTS_PERFORMANCE" ;;
  *)           WATTS="$WATTS_BALANCED" ;;
esac

"$NVIDIA_SMI" -pm 1 >/dev/null 2>&1 || true
"$NVIDIA_SMI" -pl "$WATTS"
logger -t nvidia-power-profile "profile=${PROFILE:-unknown} -> ${WATTS}W"
