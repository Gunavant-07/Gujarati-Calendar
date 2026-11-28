from typing import List, Optional
from enum import Enum
from pydantic import BaseModel, Field

class FestivalTraditionEnum(str, Enum):
    all = "all"
    hindu = "hindu"
    jain = "jain"
    bank_holiday = "bank_holiday"
    vrat = "vrat"

class FestivalItemSchema(BaseModel):
    id: str
    name_gujarati: str = Field(..., description="Gujarati name of festival (e.g. દિવાળી, પર્યુષણ)")
    name_english: str = Field(..., description="English transliteration")
    date: str = Field(..., description="YYYY-MM-DD")
    date_formatted: str = Field(..., description="e.g. 14 જાન્યુઆરી 2026, બુધવાર")
    day_number: int
    month_number: int
    year: int
    gujarati_month: str
    paksha: str
    tithi: str
    tradition: str = Field(..., description="hindu, jain, bank_holiday, vrat")
    tradition_gujarati: str
    significance: str = Field(..., description="One line significance")
    description: Optional[str] = None
    rituals: Optional[List[str]] = []
    is_major: bool = False
    is_bank_holiday: bool = False

class FestivalMonthGroupSchema(BaseModel):
    month_number: int
    month_name_gujarati: str
    month_name_english: str
    year: int
    festivals: List[FestivalItemSchema]

class FestivalListResponse(BaseModel):
    tradition: str
    year: int
    total_count: int
    grouped_by_month: List[FestivalMonthGroupSchema]
    all_festivals: List[FestivalItemSchema]
