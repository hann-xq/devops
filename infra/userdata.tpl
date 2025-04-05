#!/bin/bash
sudo apt update 
sudo apt install -y git curl

# nmv installation
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs  

node -v 
npm -v   

sudo git clone -b 6-create-a-backend-with-high-availability ${repo_url}
cd 13


# Add Docker's official GPG key:
sudo apt  -y install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
sudo tee /etc/apt/sources.list.d/docker.list > /dev/nullsudo apt-get update

# Install Docker
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Install Docker Compose
sudo apt-get update
sudo apt-get install docker-compose-plugin 

curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

aws rds describe-db-instances --query "DBInstances[?DBInstanceIdentifier=='myapp-db'].Endpoint.Address" --output text


# sudo bash dockerize.sh build
cd frontend
sudo npm i
sudo npm run build 

sudo systemctl enable docker
sudo systemctl restart docker
sudo systemctl status docker

# sudo bash dockerize.sh run




