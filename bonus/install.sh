#!/bin/bash
set -e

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

if ! command -v helm &> dev/null; then
	echo "installing Helm..."
	curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4 | bash
fi


if ! systemctl is-active --quiet docker; then
	echo  " installing docker engine"
	sudo dnf config-manager addrepo --from-repofile https://download.docker.com/linux/fedora/docker-ce.repo
	sudo dnf install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
	sudo systemctl enable --now docker
fi

if ! k3d cluster list | grep -q "P3-CL"; then
	echo "Creating k3d cluster..."
	k3d cluster create P3-CL --api-port 6443 -p "8888:80@loadbalancer"
fi

echo "Creating kube namespaces..."
kubectl apply -f ./yaml/namespace.yaml

echo "installing argoCD..."
kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

echo "Waiting for Argo CD to be ready..."
if ! kubectl rollout status deployment/argocd-server -n argocd --timeout=100s; then
	echo "an error occurred exiting !"
	exit 1
fi

echo "deploying argoCD application..."
kubectl apply -f ./yaml/application.yaml

echo "port forwarding argoCD to 8443"
kubectl port-forward svc/argocd-server -n argocd 8443:443 > /dev/null 2>&1 &

echo -e "\n--- ArgoCd est deploye ---"
echo -e "Mot de passe pour acceder a l'app :\n"
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
echo -e "\n--- ---"

if ! command -v gitlab &> dev/null; then
	echo "installing gitlab..."
	helm repo add gitlab https://charts.gitlab.io/
	helm repo update
fi


echo "deploying chart..."
helm upgrade --install ma-release ./confs/mon-chart
# installer gitlab ici en utilisant helm
#Your Gitlab instance must run locally.
#• Configure Gitlab to make it work with your cluster.
#• Create a dedicated namespace named gitlab.
#• Everything you did in Part 3 must work with your local Gitlab.