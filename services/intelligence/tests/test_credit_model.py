from pathlib import Path

import joblib
import pandas as pd


BASE_DIR = Path(__file__).resolve().parents[1]

MODEL_PATH = BASE_DIR / "artifacts" / "credit_model.joblib"


def test_model_artifact_exists():

    assert MODEL_PATH.exists()


def test_model_can_predict():

    artifact = joblib.load(MODEL_PATH)

    model = artifact["model"]
    features = artifact["features"]

    sample = pd.DataFrame(
        [
            {
                feature: None
                for feature in features
            }
        ]
    )

    prediction = model.predict(sample)

    probability = model.predict_proba(sample)

    assert len(prediction) == 1
    assert prediction[0] in [0, 1]

    assert probability.shape == (1, 2)

    assert 0 <= probability[0][1] <= 1