from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_fraud_assessment():
    response = client.post(
        "/api/v1/fraud/assess",
        json={
            "amount": 1000,
            "account_age_days": 365,
            "transactions_last_hour": 1,
            "distance_from_usual_location_km": 5,
            "is_new_device": False,
        },
    )

    assert response.status_code == 200

    data = response.json()

    assert data["fraud_score"] == 0
    assert data["risk_level"] == "low"
    assert data["decision"] == "approved"


def test_fraud_detects_suspicious_transaction():
    response = client.post(
        "/api/v1/fraud/assess",
        json={
            "amount": 12000,
            "account_age_days": 2,
            "transactions_last_hour": 12,
            "distance_from_usual_location_km": 600,
            "is_new_device": True,
        },
    )

    assert response.status_code == 200

    data = response.json()

    assert data["fraud_score"] == 100
    assert data["risk_level"] == "high"
    assert data["decision"] == "blocked"


def test_fraud_rejects_negative_amount():
    response = client.post(
        "/api/v1/fraud/assess",
        json={
            "amount": -100,
            "account_age_days": 365,
            "transactions_last_hour": 1,
            "distance_from_usual_location_km": 5,
            "is_new_device": False,
        },
    )

    assert response.status_code == 422