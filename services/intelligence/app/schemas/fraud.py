from pydantic import BaseModel, Field
from typing import Literal

class FraudAssessmentRequest(BaseModel):
    amount: float = Field(gt=0)
    account_age_days: int = Field(ge=0)
    transactions_last_hour: int = Field(ge=0)
    distance_from_usual_laction_km: float = Field(ge=0)

    is_new_device: bool


class FraudAssessmentResponse(BaseModel):
    fraud_score: float
    risk_level: Literal["low", "moderate", "high"]
    decision: Literal["approved", "manual_review", "blocked"]
    reasons: list[str]
