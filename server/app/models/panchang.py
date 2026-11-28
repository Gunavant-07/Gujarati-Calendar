from typing import List, Optional
from pydantic import BaseModel, Field

class ChoghadiyaSlotSchema(BaseModel):
    name_gujarati: str = Field(..., description="Gujarati name of the Choghadiya (e.g., લાભ, અમૃત)")
    name_english: str = Field(..., description="English transliteration (e.g., Labh, Amrut)")
    time_range: str = Field(..., description="Time range string (e.g., 06:22 AM - 07:54 AM)")
    start_time: str
    end_time: str
    is_auspicious: bool
    is_day: bool = True
    quality_label: str = Field(..., description="Quality tag: ઉત્તમ, શુભ, સામાન્ય, અશુભ")

class UpcomingFestivalSchema(BaseModel):
    name_gujarati: str
    name_english: str
    date_label: str
    days_remaining: int
    is_vrat: bool = False

class PanchangDailyResponse(BaseModel):
    date: str
    gregorian_formatted: str
    vikram_samvat_year: int
    gujarati_month: str
    paksha: str
    tithi: str
    tithi_special: str
    tithi_start: Optional[str] = None
    tithi_end: Optional[str] = None
    vaar: str
    planetary_lord: Optional[str] = None
    nakshatra: str
    nakshatra_end: Optional[str] = None
    yoga: str
    karana: str
    sunrise: str
    sunset: str
    moonrise: str
    moonset: str
    rahu_kaal: str
    yamaganda: str
    gulika_kaal: str
    abhijit_muhurat: str
    current_choghadiya: Optional[ChoghadiyaSlotSchema] = None
    day_choghadiya: List[ChoghadiyaSlotSchema] = []
    night_choghadiya: List[ChoghadiyaSlotSchema] = []
    upcoming_festivals: List[UpcomingFestivalSchema] = []
    festival_name: Optional[str] = None
    vrat_name: Optional[str] = None
    location: dict = Field(default_factory=lambda: {"city": "Ahmedabad", "lat": 23.0225, "lon": 72.5714})
    source: str = "Panchang Engine"

class CalendarDaySchema(BaseModel):
    date: str
    day_number: int
    gujarati_tithi: str
    gujarati_month: str
    paksha: str
    nakshatra: str = ""
    is_current_month: bool = True
    is_today: bool = False
    has_festival: bool = False
    festival_name: Optional[str] = None
    has_vrat: bool = False
    vrat_name: Optional[str] = None
    is_amas: bool = False
    is_punam: bool = False
    is_holiday: bool = False
    events: List[str] = []
    shradh: Optional[str] = None

class CalendarMonthResponse(BaseModel):
    year: int
    month: int
    month_name_english: str
    month_name_gujarati: str
    vikram_samvat_year: int
    vikram_samvat_month: str
    days: List[CalendarDaySchema]
    total_days: int

class MuhuratResultSchema(BaseModel):
    event_type: str
    event_type_gujarati: str
    date: str
    date_formatted: str
    time_window: str
    quality_tag: str
    tithi: str
    nakshatra: str
    is_highly_auspicious: bool = False

class MuhuratListResponse(BaseModel):
    event_type: str
    days_range: int
    total_count: int
    muhurats: List[MuhuratResultSchema]
