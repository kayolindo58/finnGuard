from pathlib import Path

import joblib
import pandas as pd

from sklearn.datasets import fetch_openml
from sklearn.model_selection import train_test_split

BASE_DIR = Path(__file__).resolve().parents[2]

ARTIFACTS_DIR = BASE_DIR / "artifacts"

MODEL_PATH = ARTIFACTS_DIR / "credit_model.joblib"

