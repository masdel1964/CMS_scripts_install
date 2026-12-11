#!/usr/bin/env bash
# Installa i file pubblici del monitor e configura Apache.
set -euo pipefail
if [[ ${1:-} == --help ]]; then
  echo 'Uso: sudo bash install_html.sh [--ref BRANCH_O_TAG]'
  echo 'Installa il monitor dal repository scanner, disponibile anche su /monitor/.'
  exit 0
fi
ref=main
if (($#)); then [[ $# == 2 && $1 == --ref ]] || { echo 'Opzioni non valide.' >&2; exit 1; }; ref=$2; fi
(( EUID == 0 )) || { echo 'Eseguire con sudo.' >&2; exit 1; }
command -v apt-get >/dev/null || { echo 'È richiesto Debian/Ubuntu.' >&2; exit 1; }
command -v git >/dev/null || { apt-get update; apt-get install -y git ca-certificates; }
work=$(mktemp -d); trap 'rm -rf -- "$work"' EXIT
GIT_TERMINAL_PROMPT=0 git clone --depth 1 --branch "$ref" --single-branch https://github.com/masdel1964/CMS_scan_machine.git "$work/source"
[[ -f $work/source/scan-machine_web_install.sh && -f $work/source/scan-machine_web.tgz ]] || { echo 'Archivio o installer web mancante.' >&2; exit 1; }
bash "$work/source/scan-machine_web_install.sh" "$work/source/scan-machine_web.tgz"
conf=/etc/apache2/conf-available/cms-monitor-alias.conf
if [[ -e $conf || -L $conf ]]; then echo "Configurazione già presente: $conf; alias non modificato."; exit 0; fi
cat > "$conf" <<'APACHE'
Alias /monitor/ /var/www/html/
<Directory /var/www/html>
    Options -Indexes +FollowSymLinks
    AllowOverride None
    Require all granted
    DirectoryIndex stato_macchine.html
</Directory>
APACHE
a2enconf cms-monitor-alias >/dev/null
if ! apache2ctl configtest; then a2disconf cms-monitor-alias >/dev/null; rm -f "$conf"; exit 1; fi
systemctl reload apache2
echo 'Monitor disponibile su /monitor/stato_macchine.html.'
