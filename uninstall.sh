#!/usr/bin/env bash
set -euo pipefail

sudo systemctl disable --now nvidia-power-watcher.service 2>/dev/null || true
sudo systemctl disable --now nvidia-power-profile.service 2>/dev/null || true

sudo rm -f /etc/systemd/system/nvidia-power-watcher.service
sudo rm -f /etc/systemd/system/nvidia-power-profile.service
sudo rm -f /var/local/bin/nvidia-power-profile.sh
sudo rm -f /var/local/bin/nvidia-power-watcher.sh

sudo systemctl daemon-reload
echo "Deinstalliert (/etc/default/nvidia-power-profile wurde vorsichtshalber behalten)."
