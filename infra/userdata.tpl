#!/bin/bash
sudo apt update -y
sudo apt install -y nginx git npm nodejs pm2

mkdir -p app
cd app
sudo git clone ${repo_url} 
cd simple-webapp

npm install

sudo pm2 start npm -- start