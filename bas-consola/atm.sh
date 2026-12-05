#!/usr/bin/env bash
# atm.sh - Convierte el clon de Ubuntu en el "ATM simulado"
# Uso: ./atm.sh   (correr dentro del clon, despues de conectarlo a intnet-atm)
sudo systemctl disable --now bas-vulnerable bas-segura 2>/dev/null
cd /opt/bas-consola && ./red-lab.sh 10.10.30.10 10.10.30.1 bas-atm

# levanta el dispensador simulado (puerto 9999)
if [ -f /opt/bas-consola/dispensador.sh ]; then
  /opt/bas-consola/dispensador.sh
fi

echo "ATM simulado listo: 10.10.30.10"
echo "Dispensador simulado (didactico) en el puerto 9999"
