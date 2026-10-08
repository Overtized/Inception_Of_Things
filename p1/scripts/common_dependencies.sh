sudo mkdir -p /etc/apt/apt.conf.d/
echo 'Acquire::ForceIPv4 "true";' | sudo tee /etc/apt/apt.conf.d/99force-ipv4

apt-get update -qq
apt-get install -y htop curl
# curl -fsSL https://get.docker.com | sh



# Grant non-root Docker access to vagrant user
# usermod -aG docker vagrant