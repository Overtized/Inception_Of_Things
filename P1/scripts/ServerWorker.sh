#!/bin/bash
set -e

i=0
# 2. Attente de la présence du token généré par le serveur
while [[ ! -f /vagrant/node-token || i -lt 30 ]]; do
  echo "En attente du token du serveur (/vagrant/node-token)..."
  sleep 2
  ((i++))
done

if [ ! -f /vagrant/node-token ]; then
  echo "Erreur : Le jeton du serveur reste introuvable après 1 minute d'attente." >&2
  exit 1
fi

export K3S_URL="https://192.168.56.110:6443"
export K3S_TOKEN=$(cat /vagrant/node-token)
export K3S_NODE_NAME="serverworker"
export INSTALL_K3S_EXEC="agent"

curl -sfL https://get.k3s.io | sh -s - agent