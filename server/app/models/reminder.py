from typing import Optional, List
from enum import Enum
from pydantic import BaseModel, Field

class RecurrenceTypeEnum(str, Enum):
    solar_date = "solar_date"
    tithi = "tithi"

class FrequencyEnum(str, Enum):
    yearly = "yearly"
    monthly = "monthly"
    weekly = "weekly"
    one_time = "one_time"

class LeadTimeEnum(str, Enum):
    same_day = "same_day"
    one_day_before = "1_day_before"
    three_days_before = "3_days_before"

class ReminderCreateSchema(BaseModel):
    user_id: str = Field(default="default_user", description="Unique device / user ID")
    title: str = Field(..., min_length=1, max_length=100, description="Reminder title (e.g., દાદાજીનું શ્રાદ્ધ, Birthday)")
    event_category: str = Field(default="custom", description="birthday, anniversary, shraddh, vrat, ekadashi, custom")
    recurrence_type: RecurrenceTypeEnum = Field(default=RecurrenceTypeEnum.solar_date)
    solar_date: Optional[str] = Field(None, description="YYYY-MM-DD for solar date reminders")
    tithi_month: Optional[str] = Field(None, description="Gujarati month name (e.g., ભાદરવો, કારતક)")
    tithi_paksha: Optional[str] = Field(None, description="સુદ or વદ")
    tithi_name: Optional[str] = Field(None, description="એકમ, બીજ ... પૂનમ, અમાસ")
    lead_time: LeadTimeEnum = Field(default=LeadTimeEnum.same_day)
    frequency: FrequencyEnum = Field(default=FrequencyEnum.yearly)
    time_str: str = Field(default="08:00 AM", description="Notification time string")
    notes: Optional[str] = Field(None, description="Optional user notes")

class ReminderResponseSchema(ReminderCreateSchema):
    id: str = Field(..., description="Unique reminder UUID")
    created_at: str
    is_active: bool = True
    next_occurrence_date: Optional[str] = None
    next_occurrence_label: Optional[str] = None

class ReminderGroupedResponse(BaseModel):
    upcoming: List[ReminderResponseSchema] = []
    this_month: List[ReminderResponseSchema] = []
    later: List[ReminderResponseSchema] = []
    total_count: int = 0

class FCMTokenRegisterSchema(BaseModel):
    user_id: str
    fcm_token: str
    device_platform: Optional[str] = "android"
    app_version: Optional[str] = "1.0.0"
