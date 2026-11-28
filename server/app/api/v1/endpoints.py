from datetime import date, datetime
from typing import Optional
from fastapi import APIRouter, Query, HTTPException
from app.config import settings
from app.models.panchang import (
    PanchangDailyResponse,
    CalendarMonthResponse,
    ChoghadiyaSlotSchema,
    MuhuratListResponse,
)
from app.models.reminder import (
    ReminderCreateSchema,
    ReminderResponseSchema,
    ReminderGroupedResponse,
    FCMTokenRegisterSchema,
)
from app.models.festival import FestivalListResponse
from app.models.rashi import (
    RashiDetailSchema,
    RashiListResponse,
    RashiPeriodEnum,
)
from app.models.chat import (
    ChatRequestSchema,
    ChatResponseSchema,
)
from app.services.panchang_service import panchang_service
from app.services.reminder_service import reminder_service
from app.services.festival_service import festival_service
from app.services.rashi_service import rashi_service
from app.services.chat_service import chat_service

router = APIRouter()

@router.get("/health", tags=["Health"])
async def health_check():
    return {
        "status": "healthy",
        "app": settings.APP_NAME,
        "version": settings.APP_VERSION,
        "timestamp": datetime.now().isoformat(),
    }

@router.get(
    "/panchang/daily",
    response_model=PanchangDailyResponse,
    tags=["Panchang"],
    summary="Get full daily Gujarati Panchang data",
)
async def get_daily_panchang(
    date_str: Optional[str] = Query(None, alias="date", description="Target date in YYYY-MM-DD format (defaults to today)"),
    lat: float = Query(settings.DEFAULT_LAT, description="Latitude (default Ahmedabad 23.0225)"),
    lon: float = Query(settings.DEFAULT_LON, description="Longitude (default Ahmedabad 72.5714)"),
    city: str = Query(settings.DEFAULT_CITY, description="City name"),
):
    try:
        if date_str:
            target_date = datetime.strptime(date_str, "%Y-%m-%d").date()
        else:
            target_date = date.today()
    except ValueError:
        raise HTTPException(
            status_code=400,
            detail="Invalid date format. Expected YYYY-MM-DD format.",
        )

    return await panchang_service.get_daily_panchang(
        target_date=target_date,
        lat=lat,
        lon=lon,
        city=city,
    )

@router.get(
    "/panchang/month",
    response_model=CalendarMonthResponse,
    tags=["Panchang"],
    summary="Get monthly calendar grid data with Tithi and festival markers",
)
async def get_monthly_calendar(
    year: int = Query(..., ge=1900, le=2100, description="Year (e.g. 2026)"),
    month: int = Query(..., ge=1, le=12, description="Month (1-12)"),
):
    return panchang_service.get_month_calendar(year=year, month=month)

@router.get(
    "/choghadiya/daily",
    tags=["Choghadiya"],
    summary="Get standalone Day and Night Choghadiya timeline slots",
)
async def get_daily_choghadiya(
    date_str: Optional[str] = Query(None, alias="date", description="Target date in YYYY-MM-DD format"),
    lat: float = Query(settings.DEFAULT_LAT),
    lon: float = Query(settings.DEFAULT_LON),
    city: str = Query(settings.DEFAULT_CITY),
):
    panchang = await get_daily_panchang(date_str, lat, lon, city)
    return {
        "date": panchang.date,
        "gregorian_formatted": panchang.gregorian_formatted,
        "vaar": panchang.vaar,
        "sunrise": panchang.sunrise,
        "sunset": panchang.sunset,
        "current_choghadiya": panchang.current_choghadiya,
        "day_choghadiya": panchang.day_choghadiya,
        "night_choghadiya": panchang.night_choghadiya,
    }

@router.get(
    "/muhurat",
    response_model=MuhuratListResponse,
    tags=["Muhurat"],
    summary="Get upcoming auspicious Muhurat dates and time windows by category",
)
async def get_muhurats(
    event_type: str = Query("marriage", description="Event category: marriage, griha_pravesh, vehicle, business, naming, travel, engagement"),
    days_range: int = Query(30, ge=7, le=180, description="Range of days to look ahead (30, 60, 90)"),
):
    return panchang_service.get_muhurats(
        event_type=event_type,
        days_range=days_range,
    )

# --- Reminders & Notifications Endpoints (Phase 8) ---

@router.post(
    "/reminders",
    response_model=ReminderResponseSchema,
    tags=["Reminders"],
    summary="Create a new user reminder (Solar or Tithi based)",
)
async def create_reminder(payload: ReminderCreateSchema):
    return reminder_service.create_reminder(payload)

@router.get(
    "/reminders",
    response_model=ReminderGroupedResponse,
    tags=["Reminders"],
    summary="List all reminders for a user/device grouped by upcoming, this month, and later",
)
async def get_reminders(user_id: str = Query("default_user", description="Device / User ID")):
    return reminder_service.get_grouped_reminders(user_id=user_id)

@router.delete(
    "/reminders/{reminder_id}",
    tags=["Reminders"],
    summary="Delete a reminder by ID",
)
async def delete_reminder(
    reminder_id: str,
    user_id: str = Query("default_user", description="Device / User ID"),
):
    deleted = reminder_service.delete_reminder(reminder_id=reminder_id, user_id=user_id)
    if not deleted:
        raise HTTPException(status_code=404, detail="Reminder not found")
    return {"status": "success", "message": "Reminder deleted successfully", "id": reminder_id}

@router.post(
    "/notifications/register-token",
    tags=["Notifications"],
    summary="Register an FCM device token for push notification delivery",
)
async def register_fcm_token(payload: FCMTokenRegisterSchema):
    success = reminder_service.register_fcm_token(
        user_id=payload.user_id,
        token=payload.fcm_token,
        platform=payload.device_platform or "android",
    )
    return {"status": "success", "registered": success}

# --- Festivals & Holidays Endpoints (Phase 9) ---

@router.get(
    "/festivals",
    response_model=FestivalListResponse,
    tags=["Festivals"],
    summary="Get grouped festival calendar by tradition (Hindu, Jain, Both, Bank Holidays, Vrats)",
)
async def get_festivals(
    tradition: str = Query("all", description="Tradition filter: all, hindu, jain, bank_holiday, vrat"),
    year: int = Query(2026, ge=2025, le=2030, description="Year (e.g. 2026, 2027)"),
    search: Optional[str] = Query(None, description="Search keyword in Gujarati or English"),
):
    return festival_service.get_festivals(
        tradition=tradition,
        year=year,
        search=search,
    )

# --- Rashi (Zodiac & Horoscope) Endpoints (Phase 10) ---

@router.get(
    "/rashi",
    response_model=RashiListResponse,
    tags=["Rashi"],
    summary="Get all 12 Rashis with today's summary and lucky attributes",
)
async def get_all_rashis():
    return rashi_service.get_all_rashis()

@router.get(
    "/rashi/{rashi_id}",
    response_model=RashiDetailSchema,
    tags=["Rashi"],
    summary="Get detailed daily, weekly, or monthly horoscope and lucky metadata for a specific Rashi",
)
async def get_rashi_detail(
    rashi_id: str,
    period: RashiPeriodEnum = Query(RashiPeriodEnum.TODAY, description="Timeframe: today, weekly, monthly"),
):
    detail = rashi_service.get_rashi_detail(rashi_id=rashi_id, period=period)
    if not detail:
        raise HTTPException(
            status_code=404,
            detail=f"Rashi '{rashi_id}' not found. Valid IDs: mesh, vrishabh, mithun, kark, simha, kanya, tula, vrishchik, dhan, makar, kumbh, meen",
        )
    return detail

# --- Chatbot / Ask Panchang Endpoints (Phase 11) ---

@router.post(
    "/chat",
    response_model=ChatResponseSchema,
    tags=["Chatbot"],
    summary="Ask Panchang Chatbot factual lookup query",
)
async def chat_message(payload: ChatRequestSchema):
    return await chat_service.handle_chat_message(
        message=payload.message,
        session_id=payload.session_id or "default_session",
        language=payload.language or "gu",
    )



