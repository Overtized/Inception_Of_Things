sudo systemctl stop k3s
sudo systemctl disable k3s

export K3S_URL="https://192.168.56.10:6443"
export K3S_TOKEN=$(cat /vagrant/node-token)
curl -sfL https://get.k3s.io | K3S_URL=$K3S_URL K3S_TOKEN=$K3S_TOKEN K3S_NODE_NAME="serverworker" sh - agent