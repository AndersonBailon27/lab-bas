#!/usr/bin/env bash
# modo.sh - Cambia la consola entre la version vulnerable y la corregida
# Uso: ./modo.sh vulnerable | ./modo.sh segura
case "$1" in
  vulnerable|segura) ;;
  *) echo "Uso: $0 vulnerable|segura"; exit 1 ;;
esac
sudo systemctl disable --now bas-vulnerable bas-segura 2>/dev/null
sudo systemctl enable --now "bas-$1"
sleep 2
echo "$(date '+%F %T') | modo activo: $(systemctl is-active bas-$1) bas-$1"
