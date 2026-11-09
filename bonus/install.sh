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

if ! k3d cluster list | grep -q "BONUS-CL"; then
	echo "Creating k3d cluster..."
	k3d cluster create BONUS-CL --api-port 6443 -p "8888:80@loadbalancer"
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
echo -e "username admin"
echo -e "Mot de passe pour acceder a l'app :\n"
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
echo -e "\n--- ---"

echo "fetching gitlab repo for Helm..."
helm repo add gitlab https://charts.gitlab.io/
helm repo update

echo "deploying Gitlab chart via Helm..."
helm upgrade --install gitlab gitlab/gitlab \
  --version 7.11.10 \
  -n gitlab \
  -f ./confs/gitlab-values.yaml \
  --timeout 600s \
  --skip-crds
echo "Attente de la création du mot de passe root (cela prend environ 3 à 5 minutes)..."

kubectl port-forward svc/gitlab-gitlab-shell 2222:22 -n gitlab  > /dev/null 2>&1 &

while ! kubectl get secret gitlab-gitlab-initial-root-password -n gitlab > /dev/null 2>&1; do
    sleep 5
done

echo -e "\n--- Gitlab est en cours de déploiement ---"
echo "Cela peut prendre 5 à 10 minutes pour que tout soit fonctionnel..."
echo "username root"
echo "Mot de passe root Gitlab :"
kubectl get secret gitlab-gitlab-initial-root-password -n gitlab -o jsonpath="{.data.password}" | base64 -d
echo -e "\n--- ---"


#
# 1. Création du Secret SSH dans ArgoCD
#kubectl create secret generic repo-gitlab-ssh \
#  -n argocd \
#  --from-literal=type=git \
#  --from-literal=url=ssh://git@gitlab-gitlab-shell.gitlab.svc.cluster.local:22/root/iot-infra.git \
#  --from-file=sshPrivateKey=$HOME/.ssh/id_ed25519 \
#  --from-literal=insecure=true
#
# 2. Application du label obligatoire ArgoCD
#kubectl label secret repo-gitlab-ssh -n argocd argocd.argoproj.io/secret-type=repository
#
# 3. Application du manifest d'application
#kubectl apply -f ./yaml/application.yaml -n argocd
#