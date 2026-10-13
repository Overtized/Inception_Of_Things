#!/bin/bash
set -e

if ! systemctl list-units | grep "k3d"; then
	echo -e  " installing k3d\n"
	curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v5.0.0 bash
fi

if ! systemctl list-units | grep "kubectl"; then
	echo -e  " installing kubectl\n"
	curl -LO https://dl.k8s.io/release/$(curl -Ls https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl
	chmod +x ./kubectl
	sudo mv ./kubectl /usr/local/bin/kubectl
fi

if ! systemctl list-units | grep "docker"; then
	echo -e  " installing docker engine\n"
	sudo dnf config-manager addrepo --from-repofile https://download.docker.com/linux/fedora/docker-ce.repo
	sudo dnf install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
	sudo systemctl enable --now docker
fi

# startup script for cluster

kubectl apply -f /vagrant/yaml/namespace.yaml
