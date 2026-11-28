import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_chat_tithi_query():
    response = client.post("/api/v1/chat", json={"message": "આજની તિથિ શું છે?"})
    assert response.status_code == 200
    data = response.json()
    assert "reply" in data
    assert "તિથિ" in data["reply"]
    assert data["intent_detected"] == "tithi"
    assert data["source_caption"] is not None
    assert "સંદર્ભ" in data["source_caption"]
    assert len(data["suggested_chips"]) > 0

def test_chat_choghadiya_query():
    response = client.post("/api/v1/chat", json={"message": "આજના ચોઘડિયા બતાવો"})
    assert response.status_code == 200
    data = response.json()
    assert "ચોઘડિયા" in data["reply"]
    assert data["intent_detected"] == "choghadiya"
    assert data["source_caption"] is not None

def test_chat_festival_query():
    response = client.post("/api/v1/chat", json={"message": "દિવાળી ક્યારે છે?"})
    assert response.status_code == 200
    data = response.json()
    assert data["intent_detected"] == "festival"
    assert "દિવાળી" in data["reply"] or "તહેવાર" in data["reply"]

def test_chat_rashi_query():
    response = client.post("/api/v1/chat", json={"message": "મેષ રાશિનું આજનું ભવિષ્ય"})
    assert response.status_code == 200
    data = response.json()
    assert data["intent_detected"] == "rashi"
    assert "મેષ" in data["reply"]
    assert "શુભ રંગ" in data["reply"]

def test_chat_greeting_fallback():
    response = client.post("/api/v1/chat", json={"message": "હેલો, નમસ્તે"})
    assert response.status_code == 200
    data = response.json()
    assert "નમસ્તે" in data["reply"]
    assert data["intent_detected"] == "greeting"
