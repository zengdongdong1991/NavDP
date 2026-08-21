#!/usr/bin/env bash
# Idempotent Cloud Agent bootstrap for the NavDP repository.
#
# This VM has no NVIDIA GPU, so the IsaacSim / IsaacLab closed-loop benchmark
# (eval_*_wheeled.py, teleop_*_wheeled.py) cannot run here. What IS runnable on
# CPU is the flagship NavDP navigation-policy baseline: the diffusion policy that
# turns RGB-D observations + a goal into candidate trajectories, served over HTTP.
# This script installs the CPU dependencies needed to develop and run that server
# and its Python clients.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

VENV_DIR="$REPO_ROOT/.venv"
# The stock image may ship python3 without the venv/ensurepip module.
if ! python3 -c "import ensurepip" >/dev/null 2>&1; then
  PYVER="$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"
  sudo apt-get update -qq
  sudo apt-get install -y -qq "python${PYVER}-venv" python3-pip
fi
if [ ! -x "$VENV_DIR/bin/python" ]; then
  python3 -m venv "$VENV_DIR"
fi
# shellcheck disable=SC1091
source "$VENV_DIR/bin/activate"

python -m pip install --upgrade pip wheel setuptools

# Install CPU-only PyTorch first so the CUDA wheels from PyPI are never pulled in.
python -m pip install --index-url https://download.pytorch.org/whl/cpu \
  torch==2.2.2 torchvision==0.17.2

# Remaining NavDP baseline dependencies (torch/torchvision already satisfied above).
python -m pip install -r "$REPO_ROOT/baselines/navdp/requirements.txt"

echo "NavDP CPU environment ready. Activate with: source $VENV_DIR/bin/activate"
