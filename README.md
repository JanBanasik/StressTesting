# Mamba SSM – Stress Testing & Benchmarks

Porównanie modelu **Mamba SSM** (State Space Model) z **LSTM** na danych finansowych i innych zbiorach danych szeregów czasowych.

## Struktura projektu

```
├── src/
│   └── main.py                 # Punkt wejścia – weryfikacja importów
├── notebooks/
│   ├── financial-time-series-test.ipynb      # Test Mamba na danych giełdowych
│   └── mamba-vs-lstm-benchmark.ipynb         # Benchmark Mamba vs LSTM
├── scripts/
│   └── setup_and_run.sh        # Setup środowiska + uruchomienie
├── .wheels/                    # Prebuilt CUDA wheels (nie w repo)
├── pyproject.toml              # Zależności (uv)
├── uv.lock                    # Lockfile
└── .python-version             # Python 3.11
```

## Wymagania

- **Python 3.11**
- **uv** – menedżer paczek (`curl -LsSf https://astral.sh/uv/install.sh | sh`)
- **NVIDIA GPU** z CUDA 12.x (opcjonalnie – działa też na CPU)

## Szybki start

```bash
# 1. Sklonuj repo
git clone <repo-url> && cd mamba-correct-versions

# 2. Uruchom setup
bash scripts/setup_and_run.sh

# 3. Otwórz notebooki
jupyter notebook notebooks/
```

## Prebuilt Wheels

Skrypt wymaga prebuilt wheels w `.wheels/`:
- `causal_conv1d-*.whl` – [Releases](https://github.com/Dao-AILab/causal-conv1d/releases)
- `mamba_ssm-*.whl` – [Releases](https://github.com/state-spaces/mamba/releases)

## Stack technologiczny

| Biblioteka    | Wersja       |
|---------------|-------------|
| PyTorch       | 2.1.0+cu121 |
| mamba-ssm     | 2.2.3+      |
| causal-conv1d | 1.5.3+      |
| numpy         | 1.x         |
| pandas        | 3.x         |
| scikit-learn  | 1.x         |
| yfinance      | 1.x         |

