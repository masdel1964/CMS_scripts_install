# Installazione CMS

Gli script installano i componenti dai repository GitHub pubblici. Eseguirli su un server Debian/Ubuntu con accesso a Internet, `systemd` e privilegi `sudo`. L'installer del portale richiede **Ubuntu Server 24.04**. Ogni script mostra le proprie opzioni con `--help`.

1. **Portale Laravel e database PostgreSQL**

   ```bash
   sudo bash /var/www/scripts_install/install_portale.sh --server-name portale.example.it
   ```

   Sostituire il nome con quello del server. L'installer richiede una password per l'utente `supervisor`, crea un nuovo database e configura Apache. Consultare `--help` per HTTPS e le altre opzioni. Completare la configurazione del portale e delle anagrafiche necessarie.

2. **Scanner e database scanner**

   ```bash
   sudo bash /var/www/scripts_install/install_scan-machine.sh
   ```

   L'installazione crea un nuovo database scanner e installa anche i file del monitor. Configurare `/home/master/scan-machine/.env`, in particolare i dati di accesso al database del portale, e configurare le macchine. Verificare e avviare lo scanner:

   ```bash
   cd /home/master/scan-machine
   .venv/bin/python scan_machines_start.py --check-db
   sudo ./start
   ```

3. **Pagina web del monitor**

   ```bash
   sudo bash /var/www/scripts_install/install_html.sh
   ```

   Richiede l'utente `master`, creato dall'installazione dello scanner. Configura Apache e rende il monitor disponibile su `http://NOME_SERVER/monitor/stato_macchine.html`. Il JSON è aggiornato dal servizio dello scanner.

4. **Sincronizzazione scanner → portale**

   ```bash
   sudo bash /var/www/scripts_install/install_synchronization.sh
   ```

   Richiede lo scanner installato. Lo script copia il suo `.env`: verificare `/home/master/synchronization/.env` e i collegamenti a entrambi i database. Le anagrafiche di macchine, stati e reparti devono essere allineate. Verificare senza trasferire dati, poi attivare il servizio:

   ```bash
   sudo -u master /home/master/synchronization/.venv/bin/python /home/master/synchronization/run_synchronization.py --check
   sudo systemctl enable --now cms-synchronization.service
   ```

Gli installer creano nuove installazioni: scanner, portale e sincronizzazione rifiutano le rispettive destinazioni già esistenti. Non ripristinano dati o credenziali private da un altro server. L'installazione dello scanner lascia il servizio da avviare dopo la configurazione; quella della sincronizzazione predispone il servizio senza avviare trasferimenti fino al comando indicato sopra.
