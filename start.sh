#!/bin/bash
set -e

# echo "Starting Docker service..."
# sudo systemctl start docker

echo "Launching containers..."
docker compose up --build -d

echo "Done. Containers are running."
docker compose ps
