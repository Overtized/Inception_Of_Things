#!/bin/bash
set -e


curl -sfL -4 https://get.k3s.io | INSTALL_K3S_EXEC="server --bind-address=192.168.56.110 --node-ip=192.168.56.110 --disable=traefik --disable=servicelb --disable=metrics-server" K3S_TOKEN=123456 sh -s

i=0
sudo mkdir -p /vagrant
while [[ ! -f /var/lib/rancher/k3s/server/node-token && i -lt 30 ]]; do
  echo "Waiting for k3s node-token..."
  sleep 2
  ((i++))
done
if [ ! -f /var/lib/rancher/k3s/server/node-token ]; then
    echo "couldn't generate the token..."
    exit 1
fi
sudo cp -f /var/lib/rancher/k3s/server/node-token /vagrant/node-token
sudo chmod 644 /vagrant/node-token