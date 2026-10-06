#!/bin/bash
set -e

curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --bind-address=192.168.56.110 --node-ip=192.168.56.110 --disable=traefik --disable=servicelb --disable=metrics-server" K3S_TOKEN=123456 sh -s

sudo cp /var/lib/rancher/k3s/server/node-token /vagrant/node-token
sudo chmod 644 /vagrant/node-token