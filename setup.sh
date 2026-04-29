#!/bin/bash
set -e

echo "Creating required directories..."
mkdir -p projects
mkdir -p data/mysql
mkdir -p data/redis

if [ ! -f .env ]; then
    cp .env.example .env
    echo "Copied .env.example to .env — edit it before starting."
else
    echo ".env already exists, skipping."
fi

echo "Setup complete. Run ./start.sh to launch."
