import os
import re
from datetime import date, datetime, timedelta
from typing import Dict, List, Optional, Tuple, Any

from app.models.chat import ChatResponseSchema
from app.services.panchang_service import panchang_service
from app.services.festival_service import festival_service
from app.services.rashi_service import rashi_service
from app.services.chat_router import chat_router
from app.services.rag_service import rag_service

class ChatService:
    """Unified Panchang Chatbot service routing between Type A (Factual Tools) and Type B (RAG Knowledge Base)."""

    # Default follow-up suggestions
    DEFAULT_SUGGESTIONS = [
        "આજની તિથિ?",
        "આજના ચોઘડિયા?",
        "ચોઘડિયા એટલે શું?",
        "રાહુ કાળ શું છે?",
        "આગામી એકાદશી ક્યારે છે?",
        "શુભ મુહૂર્ત ક્યારે છે?",
    ]

    # In-memory session chat history cache
    _sessions: Dict[str, List[Dict[str, str]]] = {}

    def __init__(self):
        self.api_key = os.getenv("OPENAI_API_KEY")

    async def handle_chat_message(
        self,
        message: str,
        session_id: str = "default_session",
        language: str = "gu",
    ) -> ChatResponseSchema:
        clean_msg = message.strip()
        lower_msg = clean_msg.lower()

        # Save to history
        if session_id not in self._sessions:
            self._sessions[session_id] = []
        self._sessions[session_id].append({"role": "user", "content": clean_msg})

        # 1. Route Query via LangGraph Router
        initial_state = {
            "message": clean_msg,
            "lower_msg": lower_msg,
            "language": language,
            "query_type": "",
            "intent": None,
            "reply": None,
            "source_caption": None,
            "tool_used": None,
            "suggested_chips": [],
        }

        routed_state = await chat_router.graph.ainvoke(initial_state)
        query_type = routed_state.get("query_type", "type_a_lookup")

        # 2. Branch according to query_type
        if query_type == "type_b_rag" and routed_state.get("reply"):
            # Type B: Conceptual RAG from Knowledge Base
            reply = routed_state["reply"]
            source_caption = routed_state.get("source_caption")
            intent = routed_state.get("intent", "conceptual_rag")
            tool_name = routed_state.get("tool_used", "rag_knowledge_base")
            chips = routed_state.get("suggested_chips") or self.DEFAULT_SUGGESTIONS
        else:
            # Type A: Factual Lookup or Greeting
            reply, source_caption, intent, tool_name = await self._execute_factual_tool(lower_msg, clean_msg)
            chips = self._get_relevant_chips(intent)

        # Save assistant response
        self._sessions[session_id].append({"role": "assistant", "content": reply})

        return ChatResponseSchema(
            reply=reply,
            session_id=session_id,
            source_caption=source_caption,
            intent_detected=intent,
            tool_used=tool_name,
            suggested_chips=chips,
        )

    async def _execute_factual_tool(
        self,
        lower_msg: str,
        original_msg: str,
    ) -> Tuple[str, Optional[str], str, Optional[str]]:
        today_date = date.today()

        # ─── A. Tithi & Daily Panchang Intent ───────────────────────
        if any(w in lower_msg for w in ["તિથિ", "tithi", "પંચાંગ", "panchang", "નક્ષત્ર", "nakshatra", "સૂર્યોદય", "sunrise"]):
            target_date = today_date
            date_label = "આજની"
            if "કાલ" in lower_msg or "tomorrow" in lower_msg:
                target_date = today_date + timedelta(days=1)
                date_label = "આવતીકાલની"
            elif "ગઈકાલ" in lower_msg or "yesterday" in lower_msg:
                target_date = today_date - timedelta(days=1)
                date_label = "ગઈકાલની"

            panchang = await panchang_service.get_daily_panchang(target_date)
            
            reply = (
                f"📅 {date_label} તિથિ: **{panchang.gujarati_month} {panchang.paksha} {panchang.tithi}**\n\n"
                f"• વાર: {panchang.vaar}\n"
                f"• વિક્રમ સંવત: {panchang.vikram_samvat_year}\n"
                f"• નક્ષત્ર: {panchang.nakshatra}\n"
                f"• યોગ: {panchang.yoga}\n"
                f"• સૂર્યોદય: {panchang.sunrise} | સૂર્યાસ્ત: {panchang.sunset}\n"
                f"• રાહુ કાળ: {panchang.rahu_kaal}"
            )
            if panchang.festival_name:
                reply += f"\n• તહેવાર: {panchang.festival_name}"
            if panchang.vrat_name:
                reply += f"\n• વ્રત/પર્વ: {panchang.vrat_name}"

            return reply, "સંદર્ભ: આજનું પંચાંગ (Source: Today's Panchang)", "tithi", "get_daily_panchang"

        # ─── B. Choghadiya Intent ────────────────────────────────────
        if any(w in lower_msg for w in ["ચોઘડિ", "choghadiya", "ચોઘડિયા", "શુભ ચોઘડિયા"]):
            target_date = today_date
            date_label = "આજના"
            if "કાલ" in lower_msg or "tomorrow" in lower_msg:
                target_date = today_date + timedelta(days=1)
                date_label = "આવતીકાલના"

            panchang = await panchang_service.get_daily_panchang(target_date)
            auspicious_day = [s for s in panchang.day_choghadiya if s.is_auspicious]
            auspicious_night = [s for s in panchang.night_choghadiya if s.is_auspicious]

            reply = f"⏰ **{date_label} શુભ ચોઘડિયા ({panchang.gregorian_formatted}):**\n\n"
            reply += "☀️ **દિવસના શુભ ચોઘડિયા:**\n"
            for slot in auspicious_day:
                reply += f"• **{slot.name_gujarati}** ({slot.quality_label}): {slot.time_range}\n"

            reply += "\n🌙 **રાત્રિના શુભ ચોઘડિયા:**\n"
            for slot in auspicious_night:
                reply += f"• **{slot.name_gujarati}** ({slot.quality_label}): {slot.time_range}\n"

            reply += f"\n⚠️ રાહુ કાળ (અશુભ): {panchang.rahu_kaal}"
            return reply, "સંદર્ભ: આજનું ચોઘડિયા (Source: Choghadiya Engine)", "choghadiya", "get_choghadiya"

        # ─── C. Ekadashi & Vrats Intent ─────────────────────────────
        if any(w in lower_msg for w in ["એકાદશી", "ekadashi", "અગિયારસ", "વ્રત", "vrat"]):
            festivals_res = festival_service.get_festivals(tradition="vrat", year=today_date.year)
            upcoming = [f for f in festivals_res.all_festivals if f.date >= today_date.isoformat()][:4]
            if not upcoming:
                upcoming = festivals_res.all_festivals[:3]

            reply = "🙏 **આગામી મહત્વપૂર્ણ એકાદશી અને વ્રતની તારીખો:**\n\n"
            for f in upcoming:
                reply += f"• **{f.name_gujarati}**: {f.date_formatted} ({f.gujarati_month} {f.paksha} {f.tithi})\n"
                if f.significance:
                    reply += f"  _{f.significance}_\n"

            return reply, "સંદર્ભ: વ્રત અને તહેવાર કૅલેન્ડર (Source: Festivals Engine)", "vrat", "get_festivals"

        # ─── D. Festivals & Holidays Intent ─────────────────────────
        if any(w in lower_msg for w in ["તહેવાર", "festival", "holiday", "રજા", "દિવાળી", "નવરાત્રી", "હોળી", "ઉત્તરાયણ", "diwali", "navratri"]):
            festivals_res = festival_service.get_festivals(tradition="all", year=today_date.year)
            
            matched = []
            for f in festivals_res.all_festivals:
                if (f.name_gujarati in original_msg or 
                    f.name_english.lower() in lower_msg or 
                    any(k in lower_msg for k in ["દિવાળી", "diwali"] if "દીવાળી" in f.name_gujarati or "દિવાળી" in f.name_gujarati) or
                    any(k in lower_msg for k in ["નવરાત્રી", "navratri"] if "નવરાત્રી" in f.name_gujarati or "નોરતું" in f.name_gujarati)):
                    matched.append(f)

            if matched:
                item = matched[0]
                reply = (
                    f"🎉 **{item.name_gujarati} ({item.name_english})**\n\n"
                    f"• તારીખ: **{item.date_formatted}**\n"
                    f"• પંચાંગ: {item.gujarati_month} {item.paksha} {item.tithi}\n"
                    f"• પ્રકાર: {item.tradition_gujarati}\n"
                )
                if item.is_bank_holiday:
                    reply += "• 🏛️ સરકારી રજા (Bank Holiday)\n"
                reply += f"\n{item.significance}"
                if item.rituals:
                    reply += "\n\n**વિધિ / પૂજન:**\n" + "\n".join([f"• {r}" for r in item.rituals[:3]])
                return reply, "સંદર્ભ: તહેવાર કૅલેન્ડર (Source: Festival Engine)", "festival", "get_festivals"

            upcoming = [f for f in festivals_res.all_festivals if f.date >= today_date.isoformat()][:3]
            reply = "🎊 **આગામી મુખ્ય તહેવારો:**\n\n"
            for f in upcoming:
                reply += f"• **{f.name_gujarati}**: {f.date_formatted} ({f.gujarati_month} {f.paksha} {f.tithi})\n"

            return reply, "સંદર્ભ: તહેવાર કૅલેન્ડર (Source: Festival Engine)", "festival", "get_festivals"

        # ─── E. Muhurat Intent ──────────────────────────────────────
        if any(w in lower_msg for w in ["મુહૂર્ત", "muhurat", "લગ્ન", "ખાતમુહૂર્ત", "વાહન", "ગૃહ પ્રવેશ"]):
            category = "all"
            if "લગ્ન" in lower_msg or "marriage" in lower_msg:
                category = "marriage"
            elif "ગૃહ" in lower_msg or "house" in lower_msg or "pravesh" in lower_msg:
                category = "griha_pravesh"
            elif "વાહન" in lower_msg or "vehicle" in lower_msg:
                category = "vehicle"
            elif "વેપાર" in lower_msg or "business" in lower_msg:
                category = "business"

            muhurats = await panchang_service.get_upcoming_muhurats(category=category, days_ahead=45)
            reply = "✨ **આગામી શુભ મુહૂર્તો:**\n\n"
            for m in muhurats[:4]:
                reply += f"• **{m.title}**: {m.date_formatted}\n"
                reply += f"  સમય: {m.time_window} | ગુણવત્તા: {m.quality}\n"
                if m.nakshatra:
                    reply += f"  નક્ષત્ર: {m.nakshatra} ({m.tithi})\n"

            return reply, "સંદર્ભ: મુહૂર્ત કૅલેન્ડર (Source: Muhurat Engine)", "muhurat", "get_upcoming_muhurats"

        # ─── F. Rashi Intent ────────────────────────────────────────
        rashi_mapping = {
            "મેષ": "mesh", "aries": "mesh",
            "વૃષભ": "vrishabh", "taurus": "vrishabh",
            "મિથુન": "mithun", "gemini": "mithun",
            "કર્ક": "kark", "cancer": "kark",
            "સિંહ": "simha", "leo": "simha",
            "કન્યા": "kanya", "virgo": "kanya",
            "તુલા": "tula", "libra": "tula",
            "વૃશ્ચિક": "vrishchik", "scorpio": "vrishchik",
            "ધન": "dhan", "sagittarius": "dhan",
            "મકર": "makar", "capricorn": "makar",
            "કુંભ": "kumbh", "aquarius": "kumbh",
            "મીન": "meen", "pisces": "meen",
        }
        matched_rashi = None
        for r_name, r_id in rashi_mapping.items():
            if r_name in lower_msg:
                matched_rashi = r_id
                break

        if matched_rashi or any(w in lower_msg for w in ["રાશિ", "rashi", "horoscope", "ફળાદેશ"]):
            target_rashi = matched_rashi or "mesh"
            detail = rashi_service.get_rashi_detail(target_rashi)
            if detail:
                reply = (
                    f"⭐ **{detail.name_gujarati} ({detail.name_english}) આજનું રાશિફળ:**\n\n"
                    f"{detail.headline}\n\n"
                    f"• શુભ રંગ: **{detail.lucky.lucky_color}**\n"
                    f"• શુભ અંક: **{detail.lucky.lucky_number}**\n"
                    f"• શુભ વાર: {detail.lucky.lucky_day}\n"
                    f"• સ્વામી ગ્રહ: {detail.lucky.ruling_planet}\n"
                    f"• અક્ષરો: {', '.join(detail.lucky.name_letters)}\n"
                )
                return reply, "સંદર્ભ: રાશિફળ સેવા (Source: Rashi Engine)", "rashi", "get_rashi_detail"

        # ─── G. General Assistant Fallback ──────────────────────────
        reply = (
            "નમસ્તે! હું તમારો **ગુજરાતી પંચાંગ સહાયક** છું. 🙏\n\n"
            "હું તમને નીચેની બાબતોમાં સચોટ માહિતી આપી શકું છું:\n"
            "• **આજની તિથિ, નક્ષત્ર અને ચોઘડિયા**\n"
            "• **પંચાંગ વિષયક પ્રશ્નો** (જેમ કે: ચોઘડિયા એટલે શું? રાહુ કાળ શું છે? પંચક એટલે શું?)\n"
            "• **આગામી એકાદશી, પૂનમ અને વ્રતની તારીખો**\n"
            "• **લગ્ન, વાહન કે ગૃહ પ્રવેશના શુભ મુહૂર્ત**\n"
            "• **૧૨ રાશિઓનું આજનું રાશિફળ**\n\n"
            "નીચે આપેલા સૂચવેલા પ્રશ્નોમાંથી પસંદ કરી શકો છો અથવા તમારો પ્રશ્ન લખો."
        )
        return reply, None, "greeting", None

    def _get_relevant_chips(self, intent: Optional[str]) -> List[str]:
        if intent == "tithi":
            return ["આજના ચોઘડિયા?", "આવતીકાલની તિથિ?", "ચોઘડિયા એટલે શું?", "આજનું રાશિફળ?"]
        elif intent == "choghadiya":
            return ["ચોઘડિયા એટલે શું?", "આજની તિથિ?", "રાત્રિના ચોઘડિયા?", "રાહુ કાળ શું છે?"]
        elif intent == "festival" or intent == "vrat":
            return ["એકાદશી વ્રતનું મહત્વ", "દિવાળી ક્યારે છે?", "નવરાત્રી ક્યારે છે?", "સરકારી રજાઓ?"]
        elif intent == "muhurat":
            return ["અભિજિત મુહૂર્ત એટલે શું?", "લગ્ન મુહૂર્ત", "ગૃહ પ્રવેશ મુહૂર્ત", "વાહન ખરીદી મુહૂર્ત"]
        elif intent == "rashi":
            return ["સિંહ રાશિફળ", "તુલા રાશિફળ", "કુંભ રાશિફળ", "આજના ચોઘડિયા?"]
        return self.DEFAULT_SUGGESTIONS

chat_service = ChatService()
