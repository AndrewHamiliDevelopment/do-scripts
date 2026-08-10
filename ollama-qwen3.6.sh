#!/bin/bash
set -e  # Exit immediately if any command fails safely

# 1. Wait for Cloud-Init's background apt locks to clear
echo "Waiting for apt lock..."
while fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1; do sleep 2; done

# 2. Update packages and install zstd safely
apt-get update
apt-get upgrade -y
apt-get install -y zstd curl

# 3. Install Ollama using the official installer
curl -fsSL https://ollama.com/install.sh | sh

# 4. Wait until the Ollama background daemon is completely ready
echo "Waiting for Ollama daemon to wake up..."
while ! curl -s http://127.0.0.1:11434 >/dev/null; do
    sleep 2
done

# 5. Pull the model using its absolute binary path
echo "Ollama is ready. Pulling Qwen model..."
/usr/local/bin/ollama pull qwen3.6:35b
