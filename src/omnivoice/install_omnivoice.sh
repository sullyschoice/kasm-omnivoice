#!/usr/bin/env bash
set -ex
SCRIPT_PATH="$( cd "$(dirname "$0")" ; pwd -P )"

apt-get update
apt-get install -y python3-venv

mkdir -p /opt/
cd /opt/

git clone https://github.com/k2-fsa/OmniVoice.git

cd OmniVoice
python3 -m venv venv
source venv/bin/activate
pip install torch==2.8.0+cu128 torchaudio==2.8.0+cu128 --extra-index-url https://download.pytorch.org/whl/cu128
pip install -e .

cat >/opt/OmniVoice/launch.sh <<EOL
#!/bin/bash
export LD_LIBRARY_PATH=/opt/OmniVoice/venv/lib/python3.12/site-packages/nvidia/cudnn/lib/:\$LD_LIBRARY_PATH
cd /opt/OmniVoice/
source venv/bin/activate
omnivoice-demo --ip 0.0.0.0 --port 8001
EOL

chmod +x /opt/OmniVoice/launch.sh

# Try and download the models ahead of time
python -c "
from huggingface_hub import snapshot_download
snapshot_download('k2-fsa/OmniVoice')
snapshot_download('openai/whisper-large-v3-turbo')
"

chown -R 1000:1000 /opt/OmniVoice