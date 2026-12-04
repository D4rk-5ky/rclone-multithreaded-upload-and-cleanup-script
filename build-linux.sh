#!/usr/bin/env bash
# Build from the repository root, even when called from another directory.
set -euo pipefail
project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd -- "$project_root"
if [[ "$(uname -s)" != Linux || "$(uname -m)" != x86_64 ]]; then
    echo 'This build script targets Linux x86_64.' >&2
    exit 1
fi
if [[ ! -x .venv/bin/python ]]; then
    echo 'Create .venv and install dependencies.txt first; see BUILDING.md.' >&2
    exit 1
fi
# Keep generated specs, analysis, cache and final build output out of source.
export PYINSTALLER_CONFIG_DIR="$project_root/build/pyinstaller-cache"
export PYTHONHASHSEED=0
.venv/bin/python -m PyInstaller \
    --noconfirm --clean --onefile --noupx \
    --name rclone-multithreaded-upload \
    --distpath dist/linux-x86_64 \
    --workpath build/pyinstaller \
    --specpath build \
    --collect-submodules paho.mqtt \
    rclone-multithreaded-upload.py
# These commands do not start a job or contact remote services.
dist/linux-x86_64/rclone-multithreaded-upload --version
dist/linux-x86_64/rclone-multithreaded-upload --help > /dev/null
dist/linux-x86_64/rclone-multithreaded-upload \
    --config configs/config.example.json --validate-config > /dev/null
dist/linux-x86_64/rclone-multithreaded-upload \
    --config configs/rclone-cctv-config.example.json --validate-config > /dev/null
echo 'Built and checked: dist/linux-x86_64/rclone-multithreaded-upload'
