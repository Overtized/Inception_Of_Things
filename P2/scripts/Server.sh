#!/bin/bash
set -e

curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --bind-address=192.168.56.110 --node-ip=192.168.56.110" K3S_TOKEN=123456 sh -s

i=0
sudo mkdir -p /vagrant
while [[ ! -f /var/lib/rancher/k3s/server/node-token && i -lt 50 ]]; do
  echo "Waiting for k3s node-token..."
  sleep 2
  ((i++))
done
if [ ! -f /var/lib/rancher/k3s/server/node-token ]; then
    echo "couldn't generate the token..."
    exit 1
fi
sudo cp /var/lib/rancher/k3s/server/node-token /vagrant/node-token
sudo chmod 644 /vagrant/node-token

kubectl create namespace Iot_namespace
kubectl config set-context --current --namespace=Iot_namespace
kubectl apply -f yaml/