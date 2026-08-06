#!/bin/bash

echo "Checking Docker status..."

if docker info >/dev/null 2>&1; then
    echo "Docker is already running."
else
    echo "Starting Docker Desktop..."
    open -a Docker

    echo "Waiting for Docker to start..."

    until docker info >/dev/null 2>&1; do
        sleep 2
        echo "Waiting..."
    done

    echo "Docker is ready."
fi

echo "Building Docker image..."
docker compose build

echo "Starting containers..."
docker compose up -d