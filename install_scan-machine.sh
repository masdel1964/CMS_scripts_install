#!/usr/bin/env bash
# Installa scanner, PostgreSQL e monitor usando l'installer del progetto.
set -euo pipefail
if [[ ${1:-} == --help ]]; then
  echo 'Uso: sudo bash install_scan-machine.sh [--ref BRANCH_O_TAG]'
  echo 'Crea scanner e relativo database; non ripristina dati o credenziali private.'
  exit 0
fi
ref=main
if (($#)); then [[ $# == 2 && $1 == --ref ]] || { echo 'Opzioni non valide.' >&2; exit 1; }; ref=$2; fi
(( EUID == 0 )) || { echo 'Eseguire con sudo.' >&2; exit 1; }
[[ ! -e /home/master/scan-machine && ! -L /home/master/scan-machine ]] || { echo 'Destinazione scanner già esistente: interrompo.' >&2; exit 1; }
command -v apt-get >/dev/null || { echo 'È richiesto Debian/Ubuntu.' >&2; exit 1; }
command -v git >/dev/null || { apt-get update; apt-get install -y git ca-certificates; }
work=$(mktemp -d); trap 'rm -rf -- "$work"' EXIT
GIT_TERMINAL_PROMPT=0 git clone --depth 1 --branch "$ref" --single-branch https://github.com/masdel1964/CMS_scan_machine.git "$work/source"
for f in scan-machine_install.sh scan-machine_install_corrente.tgz scan-machine_web_install.sh scan-machine_web.tgz; do [[ -f $work/source/$f ]] || { echo "File mancante: $f" >&2; exit 1; }; done
bash "$work/source/scan-machine_install.sh" "$work/source/scan-machine_install_corrente.tgz"
echo 'Configurare il file .env e le macchine; avviare poi /home/master/scan-machine/start.'
