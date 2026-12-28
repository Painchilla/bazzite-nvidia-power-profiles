#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo mkdir -p /var/local/bin /etc/systemd/system /etc/default

sudo install -m 0755 "$REPO_DIR/bin/nvidia-power-profile.sh" /var/local/bin/nvidia-power-profile.sh
sudo install -m 0755 "$REPO_DIR/bin/nvidia-power-watcher.sh" /var/local/bin/nvidia-power-watcher.sh

sudo install -m 0644 "$REPO_DIR/systemd/nvidia-power-profile.service" /etc/systemd/system/nvidia-power-profile.service
sudo install -m 0644 "$REPO_DIR/systemd/nvidia-power-watcher.service" /etc/systemd/system/nvidia-power-watcher.service

if command -v semanage >/dev/null 2>&1; then
  sudo semanage fcontext -a -t bin_t "/var/local/bin(/.*)?" 2>/dev/null || sudo semanage fcontext -m -t bin_t "/var/local/bin(/.*)?" 2>/dev/null || true
fi

if command -v restorecon >/dev/null 2>&1; then
  sudo restorecon -RFv /var/local/bin || true
fi

if command -v chcon >/dev/null 2>&1; then
  sudo chcon -t bin_t /var/local/bin/nvidia-power-*.sh 2>/dev/null || true
fi

if [ ! -f /etc/default/nvidia-power-profile ]; then
  cat <<'EOF' | sudo tee /etc/default/nvidia-power-profile >/dev/null
NVIDIA_WATTS_POWER_SAVER=175
NVIDIA_WATTS_BALANCED=250
NVIDIA_WATTS_PERFORMANCE=300
EOF
  sudo chmod 0644 /etc/default/nvidia-power-profile
fi

sudo systemctl daemon-reload
sudo systemctl enable --now nvidia-power-profile.service
sudo systemctl enable --now nvidia-power-watcher.service
