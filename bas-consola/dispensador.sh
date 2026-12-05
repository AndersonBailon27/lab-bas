#!/usr/bin/env bash
# dispensador.sh - Instala y arranca el dispensador simulado del cajero (ATM).
# Uso (dentro del ATM):  ./dispensador.sh
# Deja el servicio bas-dispensador escuchando en el puerto 9999.
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"

# 1) copia el script del dispensador a /opt/bas-consola
sudo cp "$DIR/dispensador.py" /opt/bas-consola/dispensador.py

# 2) crea el servicio systemd
sudo tee /etc/systemd/system/bas-dispensador.service >/dev/null <<'UNIT'
[Unit]
Description=Dispensador simulado del cajero ATM (laboratorio BAS)
After=network.target

[Service]
ExecStart=/usr/bin/python3 /opt/bas-consola/dispensador.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT

# 3) activa y arranca
sudo systemctl daemon-reload
sudo systemctl enable --now bas-dispensador
sleep 1

echo "----------------------------------------------"
echo "Dispensador simulado: $(systemctl is-active bas-dispensador)"
echo "Puerto a la escucha:"
sudo ss -lntp | grep 9999 || true
echo "----------------------------------------------"
echo "Probar:  echo DISPENSAR | nc 10.10.30.10 9999"
