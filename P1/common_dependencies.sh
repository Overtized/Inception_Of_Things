# Install Docker
# Rendre cette commande prioritaire au début de common_dependencies.sh
sudo mkdir -p /etc/apt/apt.conf.d/
echo 'Acquire::ForceIPv4 "true";' | sudo tee /etc/apt/apt.conf.d/99force-ipv4

apt-get update -qq
apt-get install -y htop curl
curl -fsSL https://get.docker.com | sh


#install k3s aswell but make a script for server and one for sw
# Grant non-root Docker access to vagrant user
usermod -aG docker vagrant