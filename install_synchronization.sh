#!/usr/bin/env bash
# Installa la sincronizzazione; il servizio viene predisposto ma non avviato.
set -euo pipefail
if [[ ${1:-} == --help ]]; then
  echo 'Uso: sudo bash install_synchronization [--ref BRANCH_O_TAG]'
  echo 'Richiede scanner installato e configurato. Copia le sue credenziali in un file privato.'
  exit 0
fi
ref=main
if (($#)); then [[ $# == 2 && $1 == --ref ]] || { echo 'Opzioni non valide.' >&2; exit 1; }; ref=$2; fi
(( EUID == 0 )) || { echo 'Eseguire con sudo.' >&2; exit 1; }
dest=/home/master/synchronization
[[ ! -e $dest && ! -L $dest ]] || { echo 'Destinazione già esistente: interrompo.' >&2; exit 1; }
[[ ! -e /etc/systemd/system/cms-synchronization.service ]] || { echo 'Servizio già presente: interrompo.' >&2; exit 1; }
[[ -f /home/master/scan-machine/.env && -x /home/master/scan-machine/.venv/bin/python ]] || { echo 'Installare e configurare prima lo scanner.' >&2; exit 1; }
id master >/dev/null || { echo 'Utente master mancante.' >&2; exit 1; }
command -v apt-get >/dev/null || { echo 'È richiesto Debian/Ubuntu.' >&2; exit 1; }
apt-get update
apt-get install -y git ca-certificates python3 python3-venv python3-pip
GIT_TERMINAL_PROMPT=0 git clone --depth 1 --branch "$ref" --single-branch https://github.com/masdel1964/CMS_synchronization.git "$dest"
install -m 0600 -o master -g master /home/master/scan-machine/.env "$dest/.env"
python3 -m venv "$dest/.venv"
"$dest/.venv/bin/python" -m pip install -r "$dest/requirements.txt"
install -d "$dest/logs"
chown -R master:master "$dest"
# L'unità originale usa il virtualenv scanner; override per dipendenze indipendenti.
install -m 0644 "$dest/cms-synchronization.service" /etc/systemd/system/cms-synchronization.service
install -d /etc/systemd/system/cms-synchronization.service.d
cat > /etc/systemd/system/cms-synchronization.service.d/python.conf <<'UNIT'
[Service]
ExecStart=
ExecStart=/home/master/synchronization/.venv/bin/python /home/master/synchronization/run_synchronization.py
UNIT
systemctl daemon-reload
echo 'Configurare /home/master/synchronization/.env, verificare con:'
echo '  sudo -u master /home/master/synchronization/.venv/bin/python /home/master/synchronization/run_synchronization.py --check'
echo 'Avviare i trasferimenti e abilitarli al boot: sudo systemctl enable --now cms-synchronization.service'
