#!/usr/bin/env bash
# Installa il portale con l'installer ufficiale del repository su Ubuntu 24.04.
set -euo pipefail
if [[ ${1:-} == --help ]]; then
  echo 'Uso: sudo bash install_portale.sh --server-name NOME [opzioni installer portale]'
  echo 'Scarica la ramo main via HTTPS; --release e --repository possono essere specificati.'
  echo 'L’installer richiede una destinazione nuova e una password supervisor.'
  exit 0
fi
(( EUID == 0 )) || { echo 'Eseguire con sudo.' >&2; exit 1; }
command -v apt-get >/dev/null || { echo 'È richiesto Ubuntu 24.04.' >&2; exit 1; }
command -v git >/dev/null || { apt-get update; apt-get install -y git ca-certificates; }
repo=https://github.com/masdel1964/CMS_WebPortal.git
release=main
args=("$@")
for ((i=0;i<${#args[@]};i++)); do
  case ${args[i]} in
    --repository|--release) ((i+1<${#args[@]})) || { echo 'Opzione senza valore.' >&2; exit 1; }; key=${args[i]}; ((i+=1)); if [[ $key == --repository ]]; then repo=${args[i]}; else release=${args[i]}; fi;;
  esac
done
work=$(mktemp -d); trap 'rm -rf -- "$work"' EXIT
GIT_TERMINAL_PROMPT=0 git clone --depth 1 --branch "$release" --single-branch "$repo" "$work/portale"
[[ -f $work/portale/scripts/install_portale_ubuntu.sh ]] || { echo 'Installer non presente nella release scelta.' >&2; exit 1; }
bash "$work/portale/scripts/install_portale_ubuntu.sh" --repository "$repo" --release "$release" "$@"
