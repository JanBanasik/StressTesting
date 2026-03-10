# ... (początek bez zmian) ...

# ----------------------------------------------------------
# 3. Instalacja zależności - PRECYZYJNA
# ----------------------------------------------------------
echo "[INFO] Instaluję konkretne wersje bazowe..."

# 1. Instalujemy dokładnie tego Torcha, którego wymagają Twoje wheels
# UWAGA: Jeśli Twój wheel ma w nazwie torch2.5, trzymamy się 2.5.1
uv pip install "torch==2.5.1" "torchvision" "torchaudio" --index-url https://download.pytorch.org/whl/cu121

# 2. Instalujemy resztę standardowych bibliotek (bez usuwania torcha)
uv pip install numpy pandas matplotlib scikit-learn yfinance ipywidgets tqdm

echo "[OK] Zależności bazowe zainstalowane."

# ----------------------------------------------------------
# 4. Instalacja prebuilt wheels (causal-conv1d + mamba-ssm)
# ----------------------------------------------------------
echo "[INFO] Instaluję prebuilt wheels z $WHEELS_DIR..."

# Używamy --no-deps, żeby uv nie próbował dociągać innych wersji torcha
# przy instalacji tych konkretnych plików .whl
uv pip install --reinstall --no-deps "$CAUSAL_WHL"
uv pip install --reinstall --no-deps "$MAMBA_WHL"

echo "[OK] Prebuilt wheels zainstalowane."

# ... (reszta weryfikacji bez zmian) ...