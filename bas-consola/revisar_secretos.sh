#!/usr/bin/env bash
# revisar_secretos.sh - P03 (ejecutar en Ubuntu, dentro de /opt/bas-consola)
for f in app_vulnerable.py app_segura.py; do
  echo "== $f =="
  grep -nE 'secret_key *= *"|md5\(' "$f" && echo "  -> HALLAZGO: secreto fijo o hash debil" \
                                          || echo "  -> sin secretos incrustados"
done
echo "== usuarios.json =="
grep -c '\$argon2id\$' usuarios.json | xargs -I{} echo "  hashes Argon2id encontrados: {}"
