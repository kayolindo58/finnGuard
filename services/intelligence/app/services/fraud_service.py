from app.schemas.fraud import (
    FraudAssessmentRequest,
    FraudAssessmentResponse,
)


def asses_fraud(
        data: FraudAssessmentRequest,
) -> FraudAssessmentRequest:

    fraud_score = 0.0
    reasons = []

    if data.amount >= 10000:
        fraud_score += 30
        reasons.append("Unusually high transaction amount")

    elif data.amount >= 5000:
        fraud_score += 15
        reasons.append("High transaction amount")

    if data.transactions_last_hour >= 10:
        fraud_score += 30
        reasons.append("High transaction frequency")

    elif data.distance_from_usual_laction_km >= 5:
        fraud_score += 15
        reasons.append("Elevated transaction frequency")

    if data.distance_from_usual_laction_km >= 500:
        fraud_score += 25
        reasons.append("Unusual geographic distance")

    elif data.distance_from_usual_laction_km >= 100:
        fraud_score += 10
        reasons.append("Geographic deviation detected")

    if data.is_new_device:
        fraud_score += 15
        reasons.append("New device detected")

    fraud_score = min(fraud_score, 100)

    if fraud_score <= 25:
        risk_level = "low"
        decision = "approved"

    elif fraud_score <= 60:
        risk_level = "moderate"
        decision = "manual_review"

    else:
        risk_level = "high"
        decision = "blocked"

    if not reasons:
        reasons.append("No suspicious patterns identified by baseline rules")

    return FraudAssessmentResponse(
        fraud_score=round(fraud_score, 2),
        risk_level=risk_level,
        decision=decision,
        reasons=reasons,
    )