# Bazzite NVIDIA Power Profiles

Kopplung der Energieprofile (`power-saver`, `balanced`, `performance`) an das GPU-Power-Limit einer NVIDIA-Karte über `nvidia-smi` – ausgelegt für **Bazzite** (ostree/Atomic-kompatible Pfade unter `/var/local` und `/etc`, inklusive Unterstützung für `tuned-ppd` / `tuned-adm` sowie SELinux-Kontext-Handling).

## Voraussetzung & Grenzen prüfen

Prüfe zuerst die erlaubten Watt-Grenzen deiner Karte:

```bash
nvidia-smi -q -d POWER
```

Beispielwerte (Default `250 W`, Min `125 W`, Max `300 W`):
- `power-saver` (70 %): `175 W`
- `balanced` (100 %): `250 W`
- `performance` (120 %): `300 W`

> Hinweis: `nvidia-smi -pl` akzeptiert nur Werte zwischen **Min Power Limit** und **Max Power Limit** des VBIOS/Treibers.

## Installation

```bash
git clone <DEIN-REPO-URL>
cd bazzite-nvidia-power-profiles
./install.sh
```

`install.sh` kopiert die Skripte und Units, legt bei Bedarf `/etc/default/nvidia-power-profile` an und setzt den SELinux-Kontext für `/var/local/bin` (mit `semanage` + `restorecon` und `chcon`-Fallback, damit `systemd` keinen `203/EXEC`-Fehler wirft).

## Konfiguration anpassen

Nach der Installation kannst du die Zielwerte in `/etc/default/nvidia-power-profile` ändern:

```ini
NVIDIA_WATTS_POWER_SAVER=175
NVIDIA_WATTS_BALANCED=250
NVIDIA_WATTS_PERFORMANCE=300
```

Danach den Watcher neu starten:

```bash
sudo systemctl restart nvidia-power-watcher.service
```

## Prüfen & Debuggen

```bash
tuned-adm active
busctl --system get-property net.hadess.PowerProfiles /net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile
nvidia-smi -q -d POWER | grep -E "Power Limit|Power Draw"
systemctl status nvidia-power-watcher.service
journalctl -t nvidia-power-profile -n 20 --no-pager
```

## Deinstallation

```bash
./uninstall.sh
```
