from app.schemas.credit import (
    CreditAssessmentRequest,
    CreditAssessmentResponse,
)

def assess_credit(
        data: CreditAssessmentRequest,
) -> CreditAssessmentResponse:

    risk_score = 0.0
    reasons = []

    debt_ratio = data.monthly_debt_payment / data.monthly_income

    loan_income_ratio = data.requested_amount / data.monthly_income

    # renda comprometida mensal

    if debt_ratio > 0.50:
        risk_score += 20
        reasons.append("High monthly debt-to-income ratio")

    elif debt_ratio > 0.30:
        risk_score += 20
        reasons.append("Moderate monthly debt-to-income ratio")

    # valor solicitado em relação à renda mensal

    if loan_income_ratio > 6:
        risk_score += 30 
        reasons.append("Requested amount is high compared to monthly income")

    elif loan_income_ratio > 3:
        risk_score += 15
        reasons.append("Requested amount is moderately high compared to monthly income")

    # historico de pagakmentos

    if data.payment_history == "default":
        risk_score += 30
        reasons.append("Previous payment default")

    elif data.payment_history == "late":
        risk_score += 15
        reasons.append("Previous late payments")

        risk_score = min(risk_score, 100)

    if risk_score <= 25:
        risk_level = "low"
        decision = "approved"

    elif risk_score <= 60:
        risk_level = "moderate"
        decision = "manuel_review"

    else:
        risk_level = "high"
        decision = "rejected"

    if not reasons:
        reasons.append("No risk factors identified by the baseline rules")

    return CreditAssessmentResponse(
        risk_score=round(risk_score, 2),
        risk_level=risk_level,
        decision=decision,
        reasons=reasons,
    )
