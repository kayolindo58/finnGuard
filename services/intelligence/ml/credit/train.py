from pathlib import Path

import joblib
import pandas as pd

from sklearn.datasets import fetch_openml
from sklearn.model_selection import train_test_split
from sklearn.model_selection import train_test_split
from sklearn.compose import ColumnTransformer
from sklearn.impute import SimpleImputer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from sklearn.linear_model import LogisticRegression

BASE_DIR = Path(__file__).resolve().parents[2]

ARTIFACTS_DIR = BASE_DIR / "artifacts"

MODEL_PATH = ARTIFACTS_DIR / "credit_model.joblib"

def load_dataset():

    dataset = fetch_openml(
        name="credit-g",
        version=1,
        as_frame=True,
    )

    X = dataset.data.copy()

    y = dataset.target.astype(str).str.lower().str.strip()

    y = y.map({
        "good": 0,
        "bad": 1,
    })

    if y.isna().any():
        raise ValueError("Unexpected target labels in dataset")

    return X, y

def split_dataset(X,y):

    X_train, X_test, y_train, y_test = train_test_split(
        X,
        y,
        test_size=0.20,
        random_state=42,
        stratify=y,
    )

    return X_train, X_test, y_train, y_test


def create_preprocessor(X):

    numeric_freatures = X.select_dtypes(
        include=["number"]
    ).columns.tolist()

    categorical_features = X.select_dtypes(
        exclude=["number"]
    ).columns.tolist()

    numeric_pipeline = Pipeline([
        ("imputer", SimpleImputer(strategy="median")),
        ("encoder", OneHotEncoder()),
    ])

    categorical_pipeline = Pipeline([
        ("imputer", SimpleImputer(strategy="most_frequent")),
        ("encoder", OneHotEncoder(handle_unknown="ignore")),
    ])

    preprocessor = ColumnTransformer([
        ("numeric", numeric_pipeline, numeric_freatures),
        ("categorical", categorical_pipeline, categorical_features),
    ])

    return preprocessor


def create_model(X):

    prepocessor = create_preprocessor(X)

    model = Pipeline([
        ("preprocessor", prepocessor),
        (
            "classifier",
            LogisticRegression(
                max_iter=2000,
                class_weight="balanced",
                random_state=42,
            ),
        ),
    ])

    return model


def train():

    print("Loanding dataset..")

    X, y = load_dataset()

    print(f"Dataset size: {len(X)}")
    print(f"Features: {len(X.columns)}")

    X_train, X_test, y_train, y_test = split_dataset(X, y)

    print("Creating model..")

    model = create_model(X)

    print("Training model..")

    model.fit(X_train, y_train)

    print("Saving model..")

    ARTIFACTS_DIR.mkdir(parents=True, exist_ok=True)

    artifact = {
        
        "model": model,
        "features": X.columns.tolist(),
        "target_positive_class": "bad",
        "dataset": "OpenML credit-g",
        "random_state": 42,
    }
    
    joblib.dump(artifact, MODEL_PATH)
    
    print(f"Model saved at: {MODEL_PATH}")
    
    return model, X_test, y_test

if __name__ == "__main__":
    train()

