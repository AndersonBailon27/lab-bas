#!/usr/bin/env bash
# segmentacion.sh - P05 (ejecutar desde Kali y luego desde el ATM simulado)
probar(){ if nc -z -w 2 "$1" "$2" 2>/dev/null; then r=ABIERTO; else r=BLOQUEADO; fi
          echo "$(date '+%F %T') | P05 | $(hostname) -> $1:$2 | $r | esperado: $3"; }
probar 10.10.20.10 8080 ABIERTO     # consola web (permitido)
probar 10.10.20.10 22   BLOQUEADO   # SSH del servidor (solo desde VM admin si se habilita)
probar 10.10.30.10 22   BLOQUEADO   # oficina -> ATM (denegado)
probar 10.10.10.100 22  BLOQUEADO   # ATM -> oficina (denegado, correr desde ATM)
