#!/usr/bin/env bash
# Day-to-day start script for Old York Court Records
# Run this every time you want to start the app after the initial setup.
# For first-time setup, use setup_and_run.sh instead.
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"

########################################
# 1. Load environment variables
########################################
ENV_FILE=".env.development.local"
if [ ! -f "$ENV_FILE" ]; then
  echo "[ERROR] $ENV_FILE not found."
  echo "        Run ./setup_and_run.sh first to create it."
  exit 1
fi
export $(grep -v '^#' "$ENV_FILE" | xargs) || true

########################################
# 2. Activate Conda environment
########################################
if command -v conda >/dev/null 2>&1; then
  set +u
  eval "$(conda shell.bash hook)" || true

  # Detect env name from oyhsenv.yml
  CONDA_ENV_FILE="oyhsenv.yml"
  [ -f "oyhsenv.yaml" ] && CONDA_ENV_FILE="oyhsenv.yaml"
  ENV_NAME="$(awk '/^name:/ {print $2; exit}' "$CONDA_ENV_FILE" 2>/dev/null || echo '')"

  if [ -n "${ENV_NAME:-}" ] && conda env list | awk '{print $1}' | grep -qx "$ENV_NAME"; then
    conda activate "$ENV_NAME"
    CONDA_ENV_BIN="$(conda info --base)/envs/$ENV_NAME/bin"
    export PATH="$CONDA_ENV_BIN:$PATH"
    echo "[OK] Conda env '$ENV_NAME' activated."
  else
    echo "[WARN] Conda env '$ENV_NAME' not found – using system Ruby."
    echo "       If this fails, run ./setup_and_run.sh to rebuild the environment."
  fi
  set -u
else
  echo "[WARN] Conda not found – using system Ruby."
fi

########################################
# 3. Start Rails server
########################################
echo
echo "==============================================="
echo "[INFO] Starting Rails server on http://0.0.0.0:3000"
echo "       Press CTRL+C to stop."
echo "==============================================="
echo

bundle exec rails server -b 0.0.0.0 -p 3000
