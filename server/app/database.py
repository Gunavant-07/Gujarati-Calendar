import logging
from datetime import datetime
from typing import Optional, Dict, Any, List
from pymongo import MongoClient
from pymongo.errors import PyMongoError
from app.config import settings

logger = logging.getLogger(__name__)

class DatabaseManager:
    def __init__(self):
        self.client: Optional[MongoClient] = None
        self.db = None
        self._memory_cache: Dict[str, Any] = {}
        self._connect()

    def _connect(self):
        try:
            self.client = MongoClient(
                settings.MONGODB_URI,
                serverSelectionTimeoutMS=2000,
                connectTimeoutMS=2000
            )
            # Verify connection
            self.client.admin.command('ping')
            self.db = self.client[settings.MONGODB_DB_NAME]
            # Ensure indexes
            self.db.panchang_cache.create_index([("cache_key", 1)], unique=True)
            self.db.reminders.create_index([("user_id", 1)])
            self.db.fcm_tokens.create_index([("user_id", 1)], unique=True)
            logger.info("Successfully connected to MongoDB.")
        except Exception as e:
            logger.warning(f"MongoDB connection failed: {e}. Utilizing in-memory cache fallback.")
            self.client = None
            self.db = None

    def _make_key(self, date_str: str, lat: float, lon: float) -> str:
        return f"{date_str}_{round(lat, 2)}_{round(lon, 2)}"

    def get_panchang_cache(self, date_str: str, lat: float, lon: float) -> Optional[Dict[str, Any]]:
        key = self._make_key(date_str, lat, lon)
        if self.db is not None:
            try:
                record = self.db.panchang_cache.find_one({"cache_key": key})
                if record and "data" in record:
                    return record["data"]
            except PyMongoError as e:
                logger.warning(f"MongoDB read error: {e}. Checking in-memory cache.")
        
        return self._memory_cache.get(key)

    def set_panchang_cache(self, date_str: str, lat: float, lon: float, data: Dict[str, Any]) -> None:
        key = self._make_key(date_str, lat, lon)
        self._memory_cache[key] = data
        if self.db is not None:
            try:
                self.db.panchang_cache.update_one(
                    {"cache_key": key},
                    {"$set": {"cache_key": key, "data": data, "date": date_str}},
                    upsert=True
                )
            except PyMongoError as e:
                logger.warning(f"MongoDB write error: {e}")

    # Reminder and FCM Operations
    def create_reminder(self, reminder_data: Dict[str, Any]) -> str:
        import uuid
        reminder_id = reminder_data.get("id") or str(uuid.uuid4())
        reminder_data["id"] = reminder_id
        reminder_data["created_at"] = reminder_data.get("created_at") or datetime.now().isoformat()

        if self.db is not None:
            try:
                self.db.reminders.insert_one(dict(reminder_data))
                return reminder_id
            except PyMongoError as e:
                logger.warning(f"MongoDB insert reminder error: {e}")

        # In-memory storage fallback
        if not hasattr(self, "_memory_reminders"):
            self._memory_reminders = []
        self._memory_reminders.append(reminder_data)
        return reminder_id

    def get_reminders(self, user_id: str) -> List[Dict[str, Any]]:
        if self.db is not None:
            try:
                cursor = self.db.reminders.find({"user_id": user_id}, {"_id": 0})
                return list(cursor)
            except PyMongoError as e:
                logger.warning(f"MongoDB get reminders error: {e}")

        # In-memory fallback
        if not hasattr(self, "_memory_reminders"):
            self._memory_reminders = []
        return [r for r in self._memory_reminders if r.get("user_id") == user_id]

    def delete_reminder(self, reminder_id: str, user_id: str) -> bool:
        if self.db is not None:
            try:
                res = self.db.reminders.delete_one({"id": reminder_id, "user_id": user_id})
                return res.deleted_count > 0
            except PyMongoError as e:
                logger.warning(f"MongoDB delete reminder error: {e}")

        # In-memory fallback
        if not hasattr(self, "_memory_reminders"):
            self._memory_reminders = []
        initial_len = len(self._memory_reminders)
        self._memory_reminders = [
            r for r in self._memory_reminders
            if not (r.get("id") == reminder_id and r.get("user_id") == user_id)
        ]
        return len(self._memory_reminders) < initial_len

    def register_fcm_token(self, user_id: str, token: str, device_info: Optional[Dict[str, Any]] = None) -> bool:
        doc = {
            "user_id": user_id,
            "fcm_token": token,
            "device_info": device_info or {},
            "updated_at": datetime.now().isoformat(),
        }
        if self.db is not None:
            try:
                self.db.fcm_tokens.update_one(
                    {"user_id": user_id},
                    {"$set": doc},
                    upsert=True
                )
                return True
            except PyMongoError as e:
                logger.warning(f"MongoDB FCM token register error: {e}")
        return True

db_manager = DatabaseManager()

