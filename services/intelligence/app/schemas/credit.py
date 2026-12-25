from typing import Literal

from pydantic import BaseModel, Field

class CreditAssesmentRequest(BaseModel):
    monthly_income: float = Field(gt=0)
    monthly_debt_payment: float = Field(ge=0)
    request_amount: float = Field(gt=0)

    payment_history: Literal["good", "late", "default"]


    class CreditAssesmentResponse(BaseModel):
        risk_score: float
        risk_level: Literal["low", "moderate", "high"]
        decision: Literal["approved", "manual_review", "rejected"]
        reasons: list[str]