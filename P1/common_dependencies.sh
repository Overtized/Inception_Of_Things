# Install Docker
apt-get update -qq
apt-get install -y htop curl
curl -fsSL https://get.docker.com | sh


#install k3s aswell but make a script for server and one for sw
# Grant non-root Docker access to vagrant user
usermod -aG docker vagrant