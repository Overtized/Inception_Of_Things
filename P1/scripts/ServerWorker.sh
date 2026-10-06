#!/bin/bash
set -e

i=0
# 2. Attente de la présence du token généré par le serveur
while [[ ! -f /vagrant/node-token || i -lt 30 ]]; do
  echo "En attente du token du serveur (/vagrant/node-token)..."
  sleep 2
  ((i++))
done

export K3S_URL="https://192.168.56.10:6443"
export K3S_TOKEN=$(cat /vagrant/node-token)
export K3S_NODE_NAME="serverworker"
export INSTALL_K3S_EXEC="agent"

curl -sfL https://get.k3s.io | sh -s - agent