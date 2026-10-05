# Install Docker
apt-get update -qq
apt-get install -y htop curl
curl -fsSL https://get.docker.com | sh

# Grant non-root Docker access to vagrant user
usermod -aG docker vagrant