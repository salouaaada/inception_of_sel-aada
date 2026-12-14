
#!/bin/bash

set -e

echo "Updating system..."
sudo apt update

echo "Installing dependencies..."
sudo apt install -y curl ca-certificates snapd git

echo "Installing Docker..."
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
rm get-docker.sh

echo "Starting Docker..."
sudo systemctl enable --now docker

echo "Adding current user to Docker group..."
sudo usermod -aG docker "$USER"

echo "Installing K3d..."
curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

echo "Installing kubectl..."
sudo snap install kubectl --classic

echo "Installation completed!"
echo "Please log out and log in again to apply Docker group permissions."
