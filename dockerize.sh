#!/bin/bash
#
# Usage:
#  build - Create docker container(s) for the application
#  run   - Run the application as container(s)
#  stop  - Stop the container(s)

# TODO: Please write a working bash script here

if [ "$1" == "build" ]; then
    apt update
    cd frontend
    apt install -y npm
    npm install
    npm run build
    cd -
    cd backend
    apt-get install -y php-pgsql
    docker compose build --no-cache
fi

if [ "$1" == "run" ]; then
    docker compose up
fi

if [ "$1" == "stop" ]; then
    docker compose stop
fi
