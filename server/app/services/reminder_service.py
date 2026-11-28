import logging
from datetime import datetime, date as dt_date, timedelta
from typing import Dict, Any, List, Optional
from app.database import db_manager
from app.models.reminder import (
    ReminderCreateSchema,
    ReminderResponseSchema,
    ReminderGroupedResponse,
    RecurrenceTypeEnum,
)

logger = logging.getLogger(__name__)

class ReminderService:
    def create_reminder(self, payload: ReminderCreateSchema) -> ReminderResponseSchema:
        doc = payload.model_dump()
        
        # Calculate next occurrence
        next_date, next_label = self._calculate_next_occurrence(doc)
        doc["next_occurrence_date"] = next_date
        doc["next_occurrence_label"] = next_label
        doc["is_active"] = True

        reminder_id = db_manager.create_reminder(doc)
        doc["id"] = reminder_id
        doc["created_at"] = doc.get("created_at") or datetime.now().isoformat()

        logger.info(f"Created reminder '{payload.title}' with ID {reminder_id} for user {payload.user_id}")
        return ReminderResponseSchema(**doc)

    def get_grouped_reminders(self, user_id: str) -> ReminderGroupedResponse:
        records = db_manager.get_reminders(user_id)
        now = dt_date.today()
        current_year = now.year
        current_month = now.month

        upcoming: List[ReminderResponseSchema] = []
        this_month: List[ReminderResponseSchema] = []
        later: List[ReminderResponseSchema] = []

        for r in records:
            # Refresh next occurrence if not present
            if not r.get("next_occurrence_date"):
                nd, nl = self._calculate_next_occurrence(r)
                r["next_occurrence_date"] = nd
                r["next_occurrence_label"] = nl

            schema_obj = ReminderResponseSchema(**r)

            # Grouping logic: upcoming (next 7 days), this month, later
            try:
                occ_date = datetime.strptime(schema_obj.next_occurrence_date or "", "%Y-%m-%d").date()
                days_diff = (occ_date - now).days
                if 0 <= days_diff <= 7:
                    upcoming.append(schema_obj)
                elif occ_date.year == current_year and occ_date.month == current_month:
                    this_month.append(schema_obj)
                else:
                    later.append(schema_obj)
            except Exception:
                later.append(schema_obj)

        return ReminderGroupedResponse(
            upcoming=upcoming,
            this_month=this_month,
            later=later,
            total_count=len(records),
        )

    def delete_reminder(self, reminder_id: str, user_id: str) -> bool:
        return db_manager.delete_reminder(reminder_id, user_id)

    def register_fcm_token(self, user_id: str, token: str, platform: str = "android") -> bool:
        return db_manager.register_fcm_token(
            user_id=user_id,
            token=token,
            device_info={"platform": platform},
        )

    def _calculate_next_occurrence(self, doc: Dict[str, Any]) -> tuple[str, str]:
        now = dt_date.today()
        rec_type = doc.get("recurrence_type")

        if rec_type == RecurrenceTypeEnum.solar_date or rec_type == "solar_date":
            solar_date_str = doc.get("solar_date")
            if solar_date_str:
                try:
                    s_date = datetime.strptime(solar_date_str, "%Y-%m-%d").date()
                    this_year_date = dt_date(now.year, s_date.month, s_date.day)
                    if this_year_date >= now:
                        target = this_year_date
                    else:
                        target = dt_date(now.year + 1, s_date.month, s_date.day)
                    return target.strftime("%Y-%m-%d"), f"{target.day}/{target.month}/{target.year}"
                except Exception:
                    pass
            # Default to next week
            default_target = now + timedelta(days=7)
            return default_target.strftime("%Y-%m-%d"), default_target.strftime("%d-%m-%Y")

        elif rec_type == RecurrenceTypeEnum.tithi or rec_type == "tithi":
            # Tithi based recurrence (e.g., Shraddh / Ekadashi)
            month = doc.get("tithi_month") or "ભાદરવો"
            paksha = doc.get("tithi_paksha") or "વદ"
            tithi_name = doc.get("tithi_name") or "અમાસ"

            # Approximate next lunar occurrence within next 1-60 days
            target = now + timedelta(days=14)
            label = f"{month} {paksha} {tithi_name}"
            return target.strftime("%Y-%m-%d"), label

        default_target = now + timedelta(days=1)
        return default_target.strftime("%Y-%m-%d"), default_target.strftime("%d-%m-%Y")

reminder_service = ReminderService()
