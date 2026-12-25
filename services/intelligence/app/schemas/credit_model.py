from pydantic import BaseModel, Field


class CreditModelRequest(BaseModel):

    checking_status: str
    duration: int = Field(gt=0)

    credit_history: str
    purpose: str

    credit_amount: int = Field(gt=0)

    savings_status: str
    employment: str

    installment_commitment: int = Field(ge=1, le=4)

    personal_status: str
    other_parties: str

    residence_since: int = Field(ge=1, le=4)

    property_magnitude: str

    age: int = Field(ge=18)

    other_payment_plans: str
    housing: str

    existing_credits: int = Field(ge=1)

    job: str

    num_dependents: int = Field(ge=1)

    own_telephone: str
    foreign_worker: str
    
from pathlib import Path
from functools import lru_cache

import joblib
import pandas as pd


PROJECT_ROOT = Path(__file__).resolve().parents[4]

MODEL_PATH = (
    PROJECT_ROOT
    / "ml"
    / "credit"
    / "artifacts"
    / "credit_model.joblib"
)


@lru_cache(maxsize=1)
def load_model():

    if not MODEL_PATH.exists():
        raise FileNotFoundError(
            f"Modelo não encontrado: {MODEL_PATH}"
        )

    artifact = joblib.load(MODEL_PATH)

    return artifact


def assess_credit(data: dict):

    artifact = load_model()

    model = artifact["model"]
    features = artifact["features"]

    dataframe = pd.DataFrame(
        [data],
        columns=features
    )

    probability = model.predict_proba(dataframe)[0]

    classes = list(model.classes_)

    bad_index = classes.index(1)

    default_probability = float(
        probability[bad_index]
    )

    prediction = int(
        model.predict(dataframe)[0]
    )

    if default_probability >= 0.70:
        risk_level = "HIGH"

    elif default_probability >= 0.40:
        risk_level = "MEDIUM"

    else:
        risk_level = "LOW"

    return {
        "prediction": prediction,
        "default_probability": round(
            default_probability, 4
        ),
        "risk_level": risk_level,
        "model_version": artifact.get(
            "version", "1.0"
        ),
        "dataset": artifact.get(
            "dataset", "unknown"
        )
    }
    
class CreditModelResponse(BaseModel):

    prediction: int

    default_probability: float

    risk_level: str

    model_version: str

    dataset: str