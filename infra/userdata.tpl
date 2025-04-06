#!/bin/bash
sudo apt update 
sudo apt install -y git curla

# nmv installation
#curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
#sudo apt-get install -y nodejs  
#
#node -v 
#npm -v   

#udo git clone ${https://gitlab+deploy-token-7756013:gldt-ih-JNQ7zoiqgJgZpn7c-@gitlab.com/saxionnl/hbo-ict/2.3-devops/2024-2025/exam-regular/13.git}
#d 13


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
sudo usermod -aG docker ubuntu

# Install Docker Compose
#sudo apt-get update
#sudo apt-get install docker-compose-plugin 
#
#sudo bash dockerize.sh build
#s
#sudo systemctl enable docker
#sudo systemctl restart docker
#sudo systemctl status docker
#
#sudo bash dockerize.sh run




