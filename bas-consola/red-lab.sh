#!/usr/bin/env bash
# red-lab.sh - Fija la IP de la VM para la red interna del laboratorio
# Uso: ./red-lab.sh <IP> <GATEWAY> [hostname]
#   Consola: ./red-lab.sh 10.10.20.10 10.10.20.1
#   ATM:     ./red-lab.sh 10.10.30.10 10.10.30.1 bas-atm
set -e
IP=$1; GW=$2; HOST=$3
[ -z "$IP" ] || [ -z "$GW" ] && { echo "Uso: $0 <IP> <GATEWAY> [hostname]"; exit 1; }
IFACE=$(ip -o link show | awk -F': ' '$2!="lo"{print $2; exit}')

echo 'network: {config: disabled}' | sudo tee /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg >/dev/null
sudo mkdir -p /etc/netplan/respaldo
sudo sh -c 'mv /etc/netplan/*.yaml /etc/netplan/respaldo/ 2>/dev/null || true'
sudo tee /etc/netplan/60-lab.yaml >/dev/null <<EOF
network:
  version: 2
  ethernets:
    $IFACE:
      addresses: [$IP/24]
      routes: [{to: default, via: $GW}]
      nameservers: {addresses: [$GW]}
EOF
sudo chmod 600 /etc/netplan/60-lab.yaml
[ -n "$HOST" ] && sudo hostnamectl set-hostname "$HOST"
sudo netplan apply
ip -br a show "$IFACE"
