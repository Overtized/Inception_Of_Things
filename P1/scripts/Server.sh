#!/bin/bash
set -e

export INSTALL_K3S_EXEC="server --bind-address=192.168.56.10 --node-ip=192.168.56.10 --disable=traefik --disable=servicelb --disable=metrics-server"

curl -sfL https://get.k3s.io | sh -

sudo cp /var/lib/rancher/k3s/server/node-token /vagrant/node-token
sudo chmod 644 /vagrant/node-token