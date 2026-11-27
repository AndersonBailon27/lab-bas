#!/usr/bin/env bash
# pruebas.sh - Pruebas inocuas P01, P02 y P04 (ejecutar desde Kali)
# Uso: ./pruebas.sh http://10.10.20.10:8080 vulnerable|segura
URL=${1:-http://10.10.20.10:8080}
VERSION=${2:-vulnerable}
mkdir -p evidencias
BIT="evidencias/bitacora_${VERSION}_$(date +%Y%m%d_%H%M%S).txt"
J=$(mktemp)
ORIGEN="$(hostname) $(hostname -I | awk '{print $1}')"
reg(){ echo "$(date '+%F %T') | $1 | $ORIGEN -> ${URL#http://} | $2" | tee -a "$BIT"; }

curl -s -c "$J" -H 'Content-Type: application/json' \
     -d '{"usuario":"operador","clave":"Operador123"}' "$URL/login" >/dev/null

# P01 - Recorrido de rutas: intenta leer un archivo senuelo fuera de /publico
C=$(curl -s -o /tmp/p01 -w '%{http_code}' -b "$J" \
      "$URL/documentos?archivo=../senuelo/fuera_de_publico.txt")
reg P01 "HTTP $C | respuesta: $(head -c 60 /tmp/p01 | tr '\n' ' ')"

# P02 - IDOR: operador (id 1) pide la terminal 102 que pertenece a admin (id 3)
C=$(curl -s -o /tmp/p02 -w '%{http_code}' -b "$J" "$URL/terminales/102")
reg P02 "HTTP $C | respuesta: $(head -c 80 /tmp/p02 | tr '\n' ' ')"

# P04 - Carga de archivos: uno permitido (.txt) y un senuelo no permitido (.html)
echo "nota de prueba BAS" > nota.txt
echo "<p>ARCHIVO SENUELO DE LABORATORIO - no deberia publicarse</p>" > senuelo.html
C=$(curl -s -o /tmp/p04a -w '%{http_code}' -b "$J" -F "archivo=@nota.txt" "$URL/subir")
reg P04a "TXT permitido -> HTTP $C | $(tr '\n' ' ' < /tmp/p04a | head -c 70)"
C=$(curl -s -o /tmp/p04b -w '%{http_code}' -b "$J" -F "archivo=@senuelo.html" "$URL/subir")
reg P04b "HTML no permitido -> HTTP $C | $(tr '\n' ' ' < /tmp/p04b | head -c 70)"
C=$(curl -s -o /dev/null -w '%{http_code}' "$URL/static/subidas/senuelo.html")
reg P04c "Publicacion del senuelo -> HTTP $C (200 = expuesto)"

rm -f "$J"; echo "Bitacora guardada en $BIT"
