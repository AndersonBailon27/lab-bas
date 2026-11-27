#!/usr/bin/env bash
# atm.sh - Convierte el clon de Ubuntu en el "ATM simulado" (sin consola web)
# Uso: ./atm.sh   (correr dentro del clon, despues de conectarlo a intnet-atm)
sudo systemctl disable --now bas-vulnerable bas-segura 2>/dev/null
cd /opt/bas-consola && ./red-lab.sh 10.10.30.10 10.10.30.1 bas-atm
echo "ATM simulado listo: 10.10.30.10 (sin dispensacion, solo cliente de prueba)"
