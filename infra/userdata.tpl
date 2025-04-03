#!/bin/bash
sudo apt update 
sudo apt install -y git curl

curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs  

# Verify the installed versions
node -v  # Should show v20+
npm -v   # Should be compatible (>=8)

# Now update npm to the latest version
npm install -g npm@latest

mkdir -p app
cd app
GITLAB_USER="gitlab+deploy-token-7756013"
DEPLOY_TOKEN="gldt-ih-JNQ7zoiqgJgZpn7c-"
REPO_URL="https://$GITLAB_USER:$DEPLOY_TOKEN@gitlab.com/saxionnl/hbo-ict/2.3-devops/2024-2025/exam-regular/13.git"
sudo git clone $REPO_URL
cd 13
pwd

# Add Docker's official GPG key:
sudo apt update
sudo apt  -y install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
sudo tee /etc/apt/sources.list.d/docker.list > /dev/nullsudo apt-get update

sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo apt update
sudo apt install -y docker.io

# Install Docker
sudo apt install -y docker-ce docker-ce-cli containerd.io

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
sudo ln -s /usr/local/bin/docker-compose /usr/bin/docker-compose

# Verify installation
docker-compose --version

sudo systemctl enable docker
sudo systemctl restart docker
sudo systemctl status docker

sudo bash dockerize.sh build
sudo bash dockerize.sh run