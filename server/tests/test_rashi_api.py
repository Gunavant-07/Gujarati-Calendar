import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_get_all_rashis():
    response = client.get("/api/v1/rashi")
    assert response.status_code == 200
    data = response.json()
    assert "rashis" in data
    assert data["total"] == 12
    assert len(data["rashis"]) == 12
    
    first = data["rashis"][0]
    assert first["id"] == "mesh"
    assert first["name_gujarati"] == "મેષ"
    assert first["name_english"] == "Aries"
    assert first["order"] == 1
    assert "અ" in first["name_letters"]

def test_get_rashi_detail_today():
    response = client.get("/api/v1/rashi/mesh?period=today")
    assert response.status_code == 200
    data = response.json()
    assert data["id"] == "mesh"
    assert data["name_gujarati"] == "મેષ"
    assert data["ruling_planet"] if "ruling_planet" in data else data["lucky"]["ruling_planet"] == "મંગળ"
    assert data["lucky"]["lucky_number"] == 9
    assert len(data["aspects"]) >= 3
    assert data["period"] == "today"

def test_get_rashi_detail_weekly_and_monthly():
    for p in ["weekly", "monthly"]:
        res = client.get(f"/api/v1/rashi/vrishabh?period={p}")
        assert res.status_code == 200
        d = res.json()
        assert d["id"] == "vrishabh"
        assert d["name_gujarati"] == "વૃષભ"
        assert d["period"] == p
        assert len(d["aspects"]) >= 3

def test_get_rashi_not_found():
    response = client.get("/api/v1/rashi/invalid_rashi")
    assert response.status_code == 404
