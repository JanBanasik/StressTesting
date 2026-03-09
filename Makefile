# ===========================================================
#  Makefile – Mamba SSM Stress Testing
#  Użycie: make help
# ===========================================================
.DEFAULT_GOAL := help
SHELL := /bin/bash

# ---- Ścieżki ----
VENV       := .venv
PYTHON     := $(VENV)/bin/python
UV         := uv
WHEELS_DIR := .wheels
SRC        := src
NOTEBOOKS  := notebooks
SCRIPTS    := scripts

# ---- Pliki wheel ----
CAUSAL_WHL := $(WHEELS_DIR)/causal_conv1d-1.5.3.post1+cu12torch2.5cxx11abiFALSE-cp311-cp311-linux_x86_64.whl
MAMBA_WHL  := $(WHEELS_DIR)/mamba_ssm-2.3.0+cu12torch2.5cxx11abiFALSE-cp311-cp311-linux_x86_64.whl

# ---- Kolory ----
GREEN  := \033[32m
YELLOW := \033[33m
CYAN   := \033[36m
RED    := \033[31m
RESET  := \033[0m
BOLD   := \033[1m

# Helper – printf z kolorami
define log
	@printf "$(1)$(2)$(RESET)\n"
endef

# ===========================================================
#  Targets
# ===========================================================

.PHONY: help venv sync install-wheels install check run \
        jupyter clean clean-all gpu-info notebooks test \
        freeze info setup

## ─── Pomoc ───────────────────────────────────────────────

help: ## Pokaż tę pomoc
	@printf "\n"
	@printf "$(BOLD)$(CYAN)  Mamba SSM – Dostępne komendy$(RESET)\n"
	@printf "$(CYAN)  ═══════════════════════════════════════$(RESET)\n"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-18s$(RESET) %s\n", $$1, $$2}'
	@printf "\n"

## ─── Setup środowiska ───────────────────────────────────

venv: $(VENV)/bin/activate ## Stwórz virtualenv Python 3.11

$(VENV)/bin/activate:
	@printf "$(YELLOW)[INFO]$(RESET) Tworzę virtualenv (.venv) z Pythonem 3.11...\n"
	$(UV) venv --python 3.11 $(VENV)
	@printf "$(GREEN)[OK]$(RESET) Virtualenv gotowy.\n"

sync: venv ## Synchronizuj zależności z pyproject.toml
	@printf "$(YELLOW)[INFO]$(RESET) Synchronizuję zależności (uv sync)...\n"
	$(UV) sync
	@printf "$(GREEN)[OK]$(RESET) Zależności zsynchronizowane.\n"

install-wheels: sync ## Zainstaluj prebuilt CUDA wheels (causal-conv1d + mamba-ssm)
	@printf "$(YELLOW)[INFO]$(RESET) Instaluję prebuilt wheels...\n"
	@test -f "$(CAUSAL_WHL)" || { printf "$(RED)[BŁĄD]$(RESET) Brakuje: $(CAUSAL_WHL)\n"; \
		printf "       Pobierz z: https://github.com/Dao-AILab/causal-conv1d/releases\n"; exit 1; }
	@test -f "$(MAMBA_WHL)" || { printf "$(RED)[BŁĄD]$(RESET) Brakuje: $(MAMBA_WHL)\n"; \
		printf "       Pobierz z: https://github.com/state-spaces/mamba/releases\n"; exit 1; }
	$(UV) pip install --reinstall "$(CAUSAL_WHL)"
	$(UV) pip install --reinstall "$(MAMBA_WHL)"
	@printf "$(GREEN)[OK]$(RESET) Wheels zainstalowane.\n"

install: install-wheels ## Pełna instalacja (venv + sync + wheels) — alias
	@printf "\n$(GREEN)$(BOLD)  ✅ Pełna instalacja zakończona!$(RESET)\n"

setup: install ## Alias dla install

## ─── Uruchamianie ────────────────────────────────────────

run: install ## Uruchom src/main.py
	@printf "\n$(CYAN)══════════════════════════════════════$(RESET)\n"
	@printf "$(BOLD)  Uruchamiam src/main.py$(RESET)\n"
	@printf "$(CYAN)══════════════════════════════════════$(RESET)\n"
	$(PYTHON) $(SRC)/main.py

jupyter: sync ## Uruchom Jupyter Notebook
	@printf "$(YELLOW)[INFO]$(RESET) Uruchamiam Jupyter...\n"
	$(UV) pip install jupyter ipywidgets --quiet
	$(PYTHON) -m jupyter notebook --notebook-dir=$(NOTEBOOKS)

## ─── Diagnostyka ─────────────────────────────────────────

check: sync ## Sprawdź czy wszystkie paczki działają
	@printf "\n$(CYAN)══════════════════════════════════════$(RESET)\n"
	@printf "$(BOLD)  Weryfikacja instalacji$(RESET)\n"
	@printf "$(CYAN)══════════════════════════════════════$(RESET)\n"
	@$(PYTHON) -c "\
import torch; \
print(f'  torch:         {torch.__version__}'); \
print(f'  CUDA:          {torch.cuda.is_available()}'); \
gpu = torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'brak'; \
print(f'  GPU:           {gpu}'); \
import numpy;      print(f'  numpy:         {numpy.__version__}'); \
import pandas;     print(f'  pandas:        {pandas.__version__}'); \
import matplotlib; print(f'  matplotlib:    {matplotlib.__version__}'); \
import sklearn;    print(f'  scikit-learn:  {sklearn.__version__}'); \
import yfinance;   print(f'  yfinance:      {yfinance.__version__}'); \
import causal_conv1d; print(f'  causal-conv1d: OK'); \
import mamba_ssm;  print(f'  mamba-ssm:     {mamba_ssm.__version__}'); \
print(); print('  ✅ Wszystko działa!'); \
"

gpu-info: ## Pokaż info o GPU (nvidia-smi)
	@command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi || printf "$(RED)[BŁĄD]$(RESET) nvidia-smi niedostępne\n"

info: venv ## Pokaż wersje Python/uv/pip
	@printf "  uv:      %s\n" "$$($(UV) --version)"
	@printf "  python:  %s\n" "$$($(PYTHON) --version)"
	@printf "  pip:     %s\n" "$$($(PYTHON) -m pip --version 2>/dev/null || echo 'niedostępny')"
	@printf "  venv:    $(VENV)\n"
	@printf "  wheels:  $(WHEELS_DIR)\n"

freeze: venv ## Wypisz zainstalowane paczki
	$(UV) pip freeze

## ─── Notebooki ───────────────────────────────────────────

notebooks: sync ## Wylistuj dostępne notebooki
	@printf "\n$(BOLD)  Dostępne notebooki:$(RESET)\n"
	@ls -1 $(NOTEBOOKS)/*.ipynb 2>/dev/null | while read f; do \
		printf "  📓 %s\n" "$$f"; \
	done
	@printf "\n  Uruchom: $(CYAN)make jupyter$(RESET)\n\n"

## ─── Testy ───────────────────────────────────────────────

test: install ## Szybki smoke test — import Mamba + forward pass
	@printf "$(YELLOW)[INFO]$(RESET) Smoke test — forward pass Mamba...\n"
	@$(PYTHON) -c "\
import torch; \
from mamba_ssm import Mamba; \
device = 'cuda' if torch.cuda.is_available() else 'cpu'; \
model = Mamba(d_model=64, d_state=16, d_conv=4, expand=2).to(device); \
x = torch.randn(1, 32, 64).to(device); \
y = model(x); \
assert y.shape == x.shape, f'Zły shape: {y.shape}'; \
print(f'  ✅ Mamba forward pass OK  (device={device}, output={y.shape})'); \
"

## ─── Czyszczenie ─────────────────────────────────────────

clean: ## Usuń __pycache__, .ipynb_checkpoints, pliki tymczasowe
	@printf "$(YELLOW)[INFO]$(RESET) Czyszczę cache...\n"
	@find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	@find . -type d -name ".ipynb_checkpoints" -exec rm -rf {} + 2>/dev/null || true
	@find . -type f -name "*.pyc" -delete 2>/dev/null || true
	@find . -type f -name "*.pyo" -delete 2>/dev/null || true
	@printf "$(GREEN)[OK]$(RESET) Wyczyszczone.\n"

clean-all: clean ## Usuń wszystko (venv, cache, eggs)
	@printf "$(RED)[UWAGA]$(RESET) Usuwam .venv...\n"
	rm -rf $(VENV)
	rm -rf *.egg-info build dist
	@printf "$(GREEN)[OK]$(RESET) Pełne czyszczenie zakończone. Uruchom $(CYAN)make install$(RESET) aby odtworzyć.\n"
