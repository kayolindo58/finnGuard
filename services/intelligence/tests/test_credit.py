from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_credit_assessment():
    response = client.post(
        "/api/v1/credit/assess",
        json={
            "monthly_income": 5000,
            "monthly_debt_payment": 1000,
            "requested_amount": 10000,
            "payment_history": "good",
        },
    )

    assert response.status_code == 200

    data = response.json()

    assert data["risk_score"] == 0
    assert data["risk_level"] == "low"
    assert data["decision"] == "approved"


def test_credit_rejects_invalid_income():
    response = client.post(
        "/api/v1/credit/assess",
        json={
            "monthly_income": 0,
            "monthly_debt_payment": 1000,
            "requested_amount": 10000,
            "payment_history": "good",
        },
    )

    assert response.status_code == 422


def test_credit_rejects_invalid_payment_history():
    response = client.post(
        "/api/v1/credit/assess",
        json={
            "monthly_income": 5000,
            "monthly_debt_payment": 1000,
            "requested_amount": 10000,
            "payment_history": "unknown",
        },
    )

    assert response.status_code == 422