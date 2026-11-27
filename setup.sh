#!/usr/bin/env bash
# setup.sh - Instala la consola BAS de laboratorio en Ubuntu Server
# Uso (desde la carpeta del repo): bash setup.sh
set -e
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
DEST=/opt/bas-consola

sudo apt-get update
sudo apt-get install -y python3-venv netcat-openbsd curl openssl

sudo mkdir -p "$DEST"
sudo chown "$USER:$USER" "$DEST"
cp "$REPO_DIR"/bas-consola/*.py "$REPO_DIR"/bas-consola/*.sh "$DEST"/
cd "$DEST"
chmod +x ./*.sh

python3 -m venv venv
./venv/bin/pip install --quiet flask argon2-cffi

mkdir -p publico senuelo static/subidas almacen_privado evidencias
echo "Manual del operador (ficticio)" > publico/manual_operador.txt
echo "SENUELO-LAB: este archivo no deberia ser legible desde la web" > senuelo/fuera_de_publico.txt

# Usuarios ficticios con hash Argon2id (mismas claves que la version vulnerable)
CLAVE_OPERADOR=Operador123 CLAVE_AUDITOR=Auditor123 CLAVE_ADMIN=Admin123 ./venv/bin/python crear_usuarios.py

# Secreto de sesion fuera del codigo
echo "BAS_SECRET_KEY=$(openssl rand -hex 32)" | sudo tee /etc/bas-consola.env >/dev/null
sudo chmod 600 /etc/bas-consola.env

# Un servicio por version; solo una corre a la vez en el puerto 8080
for v in vulnerable segura; do
sudo tee /etc/systemd/system/bas-$v.service >/dev/null <<EOF
[Unit]
Description=Consola BAS ($v) - SOLO LABORATORIO
After=network.target
Conflicts=bas-$( [ "$v" = vulnerable ] && echo segura || echo vulnerable ).service

[Service]
User=$USER
WorkingDirectory=$DEST
EnvironmentFile=/etc/bas-consola.env
ExecStart=$DEST/venv/bin/python $DEST/app_$v.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
done

sudo systemctl daemon-reload
sudo systemctl enable --now bas-vulnerable
sleep 2
systemctl is-active bas-vulnerable && echo "OK: consola BAS (vulnerable) corriendo en el puerto 8080"
