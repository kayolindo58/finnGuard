from fastapi import FastAPI

from app.core.config import settings

from app.schemas.credit import (
    CreditAssessmentRequest,
    CreditAssessmentResponse,
)

from app.schemas.fraud import (
    FraudAssessmentRequest,
    FraudAssessmentResponse,
)

from app.services.credit_service import assess_credit
from app.services.fraud_service import assess_fraud


app = FastAPI(
    title=settings.APP_NAME,
    version=settings.APP_VERSION,
    description="Financial intelligence API for FinGuard",
)


@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "application": settings.APP_NAME,
        "version": settings.APP_VERSION,
    }


@app.post(
    "/api/v1/credit/assess",
    response_model=CreditAssessmentResponse,
)
def credit_assessment(data: CreditAssessmentRequest):
    return assess_credit(data)


@app.post(
    "/api/v1/fraud/assess",
    response_model=FraudAssessmentResponse,
)
def fraud_assessment(data: FraudAssessmentRequest):
    return assess_fraud(data)

from app.schemas.credit_model import (
    CreditModelRequest,
    CreditModelResponse
)

from app.services.credit_model_service import (
    assess_credit
)

@app.post(
    "/api/v1/credit/model-assess",
    response_model=CreditModelResponse
)
def model_credit_assessment(
    request: CreditModelRequest
):

    return assess_credit(
        request.model_dump()
    )