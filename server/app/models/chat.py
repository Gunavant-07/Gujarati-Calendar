from typing import List, Optional
from datetime import datetime
from pydantic import BaseModel, Field

class ChatMessageSchema(BaseModel):
    role: str = Field(..., description="'user' or 'assistant' or 'system'")
    content: str = Field(..., description="Message text")
    timestamp: Optional[str] = Field(default_factory=lambda: datetime.now().isoformat())
    source_caption: Optional[str] = Field(None, description="Source caption for factual verification, e.g. 'સંદર્ભ: આજનું પંચાંગ'")

class ChatRequestSchema(BaseModel):
    message: str = Field(..., min_length=1, description="User's query in Gujarati or English")
    session_id: Optional[str] = Field("default_session", description="Session ID for chat history")
    language: Optional[str] = Field("gu", description="Language preference ('gu' or 'en')")

class ChatResponseSchema(BaseModel):
    reply: str = Field(..., description="Assistant's reply in Gujarati/English")
    session_id: str
    source_caption: Optional[str] = Field(None, description="Factual source verification label")
    intent_detected: Optional[str] = Field(None, description="Identified intent e.g. tithi, choghadiya, muhurat, festival, rashi")
    tool_used: Optional[str] = Field(None, description="Backend tool executed e.g. get_panchang, get_muhurat")
    suggested_chips: List[str] = Field(default_factory=list, description="Follow-up suggested query chips")
