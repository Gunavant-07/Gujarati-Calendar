from enum import Enum
from typing import List, Optional
from pydantic import BaseModel, Field

class RashiPeriodEnum(str, Enum):
    TODAY = "today"
    WEEKLY = "weekly"
    MONTHLY = "monthly"

class RashiAspectPrediction(BaseModel):
    category: str = Field(..., description="Aspect name in Gujarati e.g. સામાન્ય, કારકિર્દી, આરોગ્ય, સંબંધો")
    category_en: str = Field(..., description="Aspect name in English e.g. General, Career, Health, Relationships")
    prediction: str = Field(..., description="Horoscope text in Gujarati")
    score: int = Field(default=80, ge=0, le=100, description="Aspect score/rating percentage")

class RashiLuckyDetails(BaseModel):
    lucky_color: str = Field(..., description="શુભ રંગ")
    lucky_color_en: str = Field(..., description="Lucky Color in English")
    lucky_number: int = Field(..., description="શુભ અંક")
    lucky_day: str = Field(..., description="શુભ વાર")
    lucky_day_en: str = Field(..., description="Lucky Day in English")
    ruling_planet: str = Field(..., description="સ્વામી ગ્રહ")
    ruling_planet_en: str = Field(..., description="Ruling Planet in English")
    element: str = Field(..., description="તત્વ (અગ્નિ, પૃથ્વી, વાયુ, જળ)")
    name_letters: List[str] = Field(default_factory=list, description="નામ અક્ષરો (Syllables)")

class RashiDetailSchema(BaseModel):
    id: str = Field(..., description="Rashi ID e.g. mesh, vrishabh")
    name_gujarati: str = Field(..., description="રાશિનું ગુજરાતી નામ")
    name_english: str = Field(..., description="Rashi English name")
    symbol_gujarati: str = Field(..., description="પ્રતીક (મેષ, બળદ, વગેરે)")
    symbol_english: str = Field(..., description="Symbol English e.g. Ram, Bull")
    order: int = Field(..., ge=1, le=12, description="Zodiac order 1 to 12")
    date_range: str = Field(..., description="Gregorian date range e.g. Mar 21 - Apr 19")
    period: RashiPeriodEnum = Field(default=RashiPeriodEnum.TODAY, description="Horoscope timeframe")
    period_label_gujarati: str = Field(default="આજનું રાશિફળ", description="Timeframe label in Gujarati")
    headline: str = Field(..., description="One-line daily summary")
    aspects: List[RashiAspectPrediction] = Field(default_factory=list, description="Category-wise predictions")
    lucky: RashiLuckyDetails = Field(..., description="Lucky elements & ruling planet")

class RashiSummaryItem(BaseModel):
    id: str
    name_gujarati: str
    name_english: str
    symbol_gujarati: str
    symbol_english: str
    order: int
    name_letters: List[str]
    ruling_planet: str
    lucky_color: str
    lucky_number: int
    headline: str

class RashiListResponse(BaseModel):
    rashis: List[RashiSummaryItem]
    date: str
    total: int = 12
