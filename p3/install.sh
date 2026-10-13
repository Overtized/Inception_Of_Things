#!/bin/bash
set

if ! command -v k3d &> /dev/null; then
	echo  " installing k3d"
	curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v5.9.0 bash
fi

if ! command -v kubectl &> /dev/null; then
	echo  " installing kubectl"
	curl -LO https://dl.k8s.io/release/$(curl -Ls https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl
	chmod +x ./kubectl
	sudo mv ./kubectl /usr/local/bin/kubectl
fi

if ! systemctl is-active --quiet docker; then
	echo  " installing docker engine"
	sudo dnf config-manager addrepo --from-repofile https://download.docker.com/linux/fedora/docker-ce.repo
	sudo dnf install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
	sudo systemctl enable --now docker
fi

if ! k3d cluster list | grep -q "IoT-P3-Cluster"; then
	echo "Creating k3d cluster..."
	k3d cluster create IoT-P3-Cluster --api-port 6443 -p "8080:80@loadbalancer" -p "8888:8888@loadbalancer"
fi

# startup script for cluster
echo "Creating kube namespaces..."
kubectl apply -f ./yaml/namespace.yaml

echo "installing argoCD..."
kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

echo "Waiting for Argo CD to be ready..."
kubectl rollout status deployment/argocd-server -n argocd --timeout=100s

echo "deploying argoCD application..."
kubectl apply -f ./yaml/application.yaml
