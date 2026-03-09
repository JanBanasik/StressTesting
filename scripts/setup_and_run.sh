#!/usr/bin/env bash
# ==========================================================
#  Mamba SSM – Setup & Run (uv + Python 3.11 + CUDA wheels)
# ==========================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_DIR"

WHEELS_DIR="$PROJECT_DIR/.wheels"
VENV_DIR="$PROJECT_DIR/.venv"

# ----------------------------------------------------------
# 0. Sprawdź wymagania
# ----------------------------------------------------------
echo ""
echo "=========================================="
echo "  Mamba SSM – Setup & Run"
echo "=========================================="

if ! command -v uv &>/dev/null; then
    echo "[BŁĄD] uv nie jest zainstalowany. Instalacja:"
    echo "  curl -LsSf https://astral.sh/uv/install.sh | sh"
    exit 1
fi
echo "[OK] uv version: $(uv --version)"

# ----------------------------------------------------------
# 1. Tworzenie virtualenv (Python 3.11)
# ----------------------------------------------------------
if [ ! -d "$VENV_DIR" ]; then
    echo "[INFO] Tworzę virtualenv (.venv) z Pythonem 3.11..."
    uv venv --python 3.11 "$VENV_DIR"
else
    echo "[INFO] .venv już istnieje – pomijam tworzenie."
fi

# Aktywacja (dla subprocesów i uv pip install)
export VIRTUAL_ENV="$VENV_DIR"
export PATH="$VENV_DIR/bin:$PATH"

PYTHON="$VENV_DIR/bin/python"
echo "[OK] Python: $($PYTHON --version) @ $PYTHON"

# ----------------------------------------------------------
# 2. Detekcja GPU
# ----------------------------------------------------------
HAS_GPU=false
if command -v nvidia-smi &>/dev/null; then
    GPU_INFO=$(nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>/dev/null || true)
    if [ -n "$GPU_INFO" ]; then
        HAS_GPU=true
        echo "[OK] Wykryto NVIDIA GPU: $GPU_INFO"
    fi
fi

if [ "$HAS_GPU" = false ]; then
    echo "[INFO] Brak GPU – PyTorch zostanie zainstalowany z CUDA (wheel cu121 działa też na CPU)."
fi

# ----------------------------------------------------------
# 3. Sync zależności z pyproject.toml (torch 2.5.1 + reszta)
# ----------------------------------------------------------
echo "[INFO] Synchronizuję zależności (uv sync)..."
uv sync

echo "[OK] Zależności zsynchronizowane."

# Weryfikacja torch
TORCH_VER=$($PYTHON -c "import torch; print(torch.__version__)" 2>&1) || true
echo "[OK] PyTorch: $TORCH_VER"

# ----------------------------------------------------------
# 4. Instalacja prebuilt wheels (causal-conv1d + mamba-ssm)
# ----------------------------------------------------------
echo "[INFO] Instaluję prebuilt wheels z $WHEELS_DIR..."

CAUSAL_WHL="$WHEELS_DIR/causal_conv1d-1.5.3.post1+cu12torch2.5cxx11abiFALSE-cp311-cp311-linux_x86_64.whl"
MAMBA_WHL="$WHEELS_DIR/mamba_ssm-2.3.0+cu12torch2.5cxx11abiFALSE-cp311-cp311-linux_x86_64.whl"

if [ ! -f "$CAUSAL_WHL" ]; then
    echo "[BŁĄD] Brakuje wheela: $CAUSAL_WHL"
    echo "       Pobierz go z https://github.com/Dao-AILab/causal-conv1d/releases"
    exit 1
fi

if [ ! -f "$MAMBA_WHL" ]; then
    echo "[BŁĄD] Brakuje wheela: $MAMBA_WHL"
    echo "       Pobierz go z https://github.com/state-spaces/mamba/releases"
    exit 1
fi

# causal-conv1d najpierw (mamba-ssm od niego zależy)
echo "[INFO] Instaluję causal-conv1d z wheela..."
uv pip install --reinstall "$CAUSAL_WHL"

echo "[INFO] Instaluję mamba-ssm z wheela..."
uv pip install --reinstall "$MAMBA_WHL"

echo "[OK] Prebuilt wheels zainstalowane."

# ----------------------------------------------------------
# 5. Weryfikacja instalacji
# ----------------------------------------------------------
echo ""
echo "=========================================="
echo "  Weryfikacja instalacji"
echo "=========================================="

$PYTHON -c "
import torch
print(f'  torch:         {torch.__version__}')
print(f'  CUDA dostępna: {torch.cuda.is_available()}')
if torch.cuda.is_available():
    print(f'  GPU:           {torch.cuda.get_device_name(0)}')

import numpy; print(f'  numpy:         {numpy.__version__}')
import pandas; print(f'  pandas:        {pandas.__version__}')
import matplotlib; print(f'  matplotlib:    {matplotlib.__version__}')
import sklearn; print(f'  scikit-learn:  {sklearn.__version__}')
import yfinance; print(f'  yfinance:      {yfinance.__version__}')

import causal_conv1d; print(f'  causal-conv1d: OK')
import mamba_ssm; print(f'  mamba-ssm:     OK ({mamba_ssm.__version__})')

print()
print('  ✅ Wszystko działa!')
"

# ----------------------------------------------------------
# 6. Uruchom main.py
# ----------------------------------------------------------
echo ""
echo "=========================================="
echo "  Uruchamiam src/main.py"
echo "=========================================="
$PYTHON src/main.py
