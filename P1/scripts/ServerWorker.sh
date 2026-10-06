#!/bin/bash
set -e

if [ -f /usr/local/bin/k3s-agent-uninstall.sh ]; then
  /usr/local/bin/k3s-agent-uninstall.sh || true
fi

i=0
# 2. Attente de la présence du token généré par le serveur
while [[ ! -f /vagrant/node-token && i -lt 50 ]]; do
  echo "Waiting for the server (/vagrant/node-token)..."
  sleep 2
  ((i++))
done

if [ ! -f /vagrant/node-token ]; then
  echo "Can't find the generated token."
  exit 1
fi

export K3S_URL="https://192.168.56.110:6443"
export K3S_TOKEN=$(cat /vagrant/node-token)

curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="agent --server $K3S_URL --token $K3S_TOKEN" sh -s -