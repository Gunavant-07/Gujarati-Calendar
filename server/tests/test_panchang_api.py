import pytest
from datetime import date
from fastapi.testclient import TestClient
from app.main import app
from app.database import db_manager

client = TestClient(app)

def test_root():
    response = client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert "message" in data
    assert data["version"] == "1.0.0"

def test_health():
    response = client.get("/api/v1/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert data["app"] == "Gujarati Panchang API"

def test_daily_panchang_default():
    response = client.get("/api/v1/panchang/daily")
    assert response.status_code == 200
    data = response.json()
    
    # Assert core Panchang fields
    assert "date" in data
    assert "gregorian_formatted" in data
    assert "vikram_samvat_year" in data
    assert "gujarati_month" in data
    assert "paksha" in data
    assert "tithi" in data
    assert "vaar" in data
    assert "nakshatra" in data
    assert "yoga" in data
    assert "karana" in data
    assert "sunrise" in data
    assert "sunset" in data
    assert "rahu_kaal" in data
    assert "abhijit_muhurat" in data
    
    # Assert Choghadiya arrays
    assert len(data["day_choghadiya"]) == 8
    assert len(data["night_choghadiya"]) == 8

def test_daily_panchang_specific_date():
    response = client.get("/api/v1/panchang/daily?date=2026-09-16&city=Ahmedabad")
    assert response.status_code == 200
    data = response.json()
    
    assert data["date"] == "2026-09-16"
    assert data["vikram_samvat_year"] == 2082
    assert "બુધવાર" in data["vaar"]
    assert "ભાદરવો" in data["gujarati_month"]
    assert len(data["day_choghadiya"]) == 8

def test_daily_panchang_october_2_panchanglive_accuracy():
    response = client.get("/api/v1/panchang/daily?date=2026-10-02&city=Ahmedabad")
    assert response.status_code == 200
    data = response.json()

    assert data["date"] == "2026-10-02"
    assert data["vikram_samvat_year"] == 2082
    assert data["gujarati_month"] == "ભાદરવો"
    assert data["paksha"] == "વદ"
    assert data["tithi"] == "છઠ"
    assert "રોહિણી" in data["nakshatra"]
    assert "શુક્રવાર" in data["vaar"]
    assert data["festival_name"] == "ગાંધી જયંતી"
    assert data["vrat_name"] == "સપ્તમી (સાતમનું) શ્રાદ્ધ"


def test_daily_panchang_invalid_date():
    response = client.get("/api/v1/panchang/daily?date=invalid-date")
    assert response.status_code == 400
    assert "Invalid date format" in response.json()["detail"]

def test_monthly_calendar():
    response = client.get("/api/v1/panchang/month?year=2026&month=9")
    assert response.status_code == 200
    data = response.json()
    
    assert data["year"] == 2026
    assert data["month"] == 9
    assert data["month_name_english"] == "September"
    assert data["total_days"] == 30
    assert len(data["days"]) == 30
    assert data["days"][0]["day_number"] == 1
    assert data["days"][0]["gujarati_tithi"] != ""

def test_daily_choghadiya():
    response = client.get("/api/v1/choghadiya/daily?date=2026-09-16")
    assert response.status_code == 200
    data = response.json()
    
    assert data["date"] == "2026-09-16"
    assert "day_choghadiya" in data
    assert "night_choghadiya" in data
    assert len(data["day_choghadiya"]) == 8

def test_caching_layer():
    date_str = "2026-11-12"
    lat = 23.02
    lon = 72.57
    
    # Call once to populate cache
    res1 = client.get(f"/api/v1/panchang/daily?date={date_str}&lat={lat}&lon={lon}")
    assert res1.status_code == 200
    
    # Check cache retrieval
    cached = db_manager.get_panchang_cache(date_str, lat, lon)
    assert cached is not None
    assert cached["date"] == date_str

def test_muhurat_endpoint():
    response = client.get("/api/v1/muhurat?event_type=marriage&days_range=30")
    assert response.status_code == 200
    data = response.json()

    assert data["event_type"] == "marriage"
    assert data["days_range"] == 30
    assert "total_count" in data
    assert "muhurats" in data
    assert isinstance(data["muhurats"], list)
    if data["total_count"] > 0:
        first = data["muhurats"][0]
        assert "date" in first
        assert "time_window" in first
        assert "quality_tag" in first
        assert "tithi" in first
        assert "nakshatra" in first

def test_muhurat_categories():
    categories = ["griha_pravesh", "vehicle", "business", "naming", "travel", "engagement"]
    for cat in categories:
        res = client.get(f"/api/v1/muhurat?event_type={cat}&days_range=60")
        assert res.status_code == 200
        assert res.json()["event_type"] == cat

def test_create_and_get_reminders():
    user_id = "test_user_phase8"
    
    # 1. Create a Tithi-based reminder (Shraddh)
    payload_tithi = {
        "user_id": user_id,
        "title": "દાદાજીનું શ્રાદ્ધ",
        "event_category": "shraddh",
        "recurrence_type": "tithi",
        "tithi_month": "ભાદરવો",
        "tithi_paksha": "વદ",
        "tithi_name": "અમાસ",
        "lead_time": "1_day_before",
        "frequency": "yearly",
        "time_str": "07:30 AM",
    }
    res = client.post("/api/v1/reminders", json=payload_tithi)
    assert res.status_code == 200
    created = res.json()
    assert created["title"] == "દાદાજીનું શ્રાદ્ધ"
    assert created["recurrence_type"] == "tithi"
    assert "id" in created
    reminder_id = created["id"]

    # 2. Get grouped reminders
    get_res = client.get(f"/api/v1/reminders?user_id={user_id}")
    assert get_res.status_code == 200
    grouped = get_res.json()
    assert grouped["total_count"] >= 1

    # 3. Delete reminder
    del_res = client.delete(f"/api/v1/reminders/{reminder_id}?user_id={user_id}")
    assert del_res.status_code == 200
    assert del_res.json()["status"] == "success"

def test_fcm_token_registration():
    payload = {
        "user_id": "test_user_fcm",
        "fcm_token": "sample_fcm_device_token_xyz_123",
        "device_platform": "android",
        "app_version": "1.0.0",
    }
    res = client.post("/api/v1/notifications/register-token", json=payload)
    assert res.status_code == 200
    assert res.json()["registered"] is True


