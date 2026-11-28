"""RAG (Retrieval-Augmented Generation) Service for Explanatory/Conceptual Panchang Questions (Phase 12)."""

import os
import re
from typing import Dict, List, Optional, Tuple, Any

from app.data.knowledge_base import KNOWLEDGE_DOCUMENTS

class RAGService:
    """Handles conceptual/explanatory questions (Type B) using vector/semantic retrieval over the Panchang knowledge base."""

    def __init__(self):
        self._documents = KNOWLEDGE_DOCUMENTS
        self._openai_api_key = os.getenv("OPENAI_API_KEY")

    def retrieve(self, query: str, top_k: int = 2) -> List[Dict[str, Any]]:
        """Retrieve most relevant document chunks based on semantic keyword scoring."""
        clean_q = query.lower()
        # Tokenize query words
        q_tokens = set(re.findall(r"[\w']+", clean_q))

        scored_docs = []
        for doc in self._documents:
            score = 0
            doc_id = doc["id"]
            title = doc["title"].lower()
            keywords = [k.lower() for k in doc.get("keywords", [])]
            content_gu = doc.get("content_gujarati", "").lower()
            content_en = doc.get("content_english", "").lower()

            # Exact phrase match in keywords
            for kw in keywords:
                if kw in clean_q:
                    score += 15

            # Token overlap in title
            for token in q_tokens:
                if len(token) > 2 and token in title:
                    score += 8
                if len(token) > 2 and any(token in kw for kw in keywords):
                    score += 6
                if len(token) > 3 and (token in content_gu or token in content_en):
                    score += 2

            if score > 0:
                scored_docs.append((score, doc))

        # Sort descending by score
        scored_docs.sort(key=lambda x: x[0], reverse=True)
        return [doc for score, doc in scored_docs[:top_k]]

    async def answer_conceptual_query(
        self,
        query: str,
        language: str = "gu"
    ) -> Tuple[str, Optional[str], List[str]]:
        """Synthesize a complete explanatory answer for a conceptual query using retrieved context."""
        retrieved = self.retrieve(query, top_k=2)

        if not retrieved:
            # Fallback when no direct document matches
            fallback_reply = (
                "આ પ્રશ્ન પંચાંગના ગહન જ્યોતિષીય વિષય સાથે સંબંધિત છે. "
                "પંચાંગમાં તિથિ, વાર, નક્ષત્ર, યોગ અને કરણ આ પાંચ અંગોનું વિશેષ મહત્વ છે. "
                "તમે ચોઘડિયા, રાહુ કાળ, તિથિ, નક્ષત્ર, પંચક કે એકાદશી વિશે વિગતવાર પૂછી શકો છો."
            )
            return (
                fallback_reply,
                "સંદર્ભ: પંચાંગ જ્ઞાનકોશ (Source: Panchang Knowledge Base)",
                ["ચોઘડિયા એટલે શું?", "રાહુ કાળ શું છે?", "પંચક એટલે શું?", "એકાદશી વ્રતનું મહત્વ"]
            )

        top_doc = retrieved[0]
        title = top_doc["title"]
        content = top_doc["content_gujarati"] if language == "gu" else top_doc["content_english"]

        reply = f"📖 **{title}**\n\n{content}"

        # If there's a strong secondary match, add brief summary
        if len(retrieved) > 1 and retrieved[1]["id"] != top_doc["id"]:
            sec_doc = retrieved[1]
            sec_title = sec_doc["title"]
            reply += f"\n\n---\n💡 **સંબંધિત વિષય: {sec_title}**\n"
            sec_excerpt = sec_doc["content_gujarati"].split("\n\n")[0]
            reply += f"{sec_excerpt}"

        # Determine dynamic follow-up suggestions
        chips = self._get_followup_chips(top_doc["id"])
        source_caption = "સંદર્ભ: પંચાંગ જ્ઞાનકોશ (Source: Panchang Knowledge Base)"

        return reply, source_caption, chips

    def _get_followup_chips(self, doc_id: str) -> List[str]:
        suggestions_map = {
            "choghadiya_concept": ["આજના ચોઘડિયા?", "રાહુ કાળ શું છે?", "અમૃત ચોઘડિયું શું છે?", "આજની તિથિ?"],
            "rahu_kaal_concept": ["આજનો રાહુ કાળ?", "આજના ચોઘડિયા?", "અભિજિત મુહૂર્ત શું છે?", "આજની તિથિ?"],
            "tithi_paksha_concept": ["આજની તિથિ?", "સુદ અને વદ એટલે શું?", "આગામી એકાદશી?", "પૂનમ ક્યારે છે?"],
            "nakshatra_concept": ["આજનું નક્ષત્ર?", "પુષ્ય નક્ષત્ર શું છે?", "મારા બાળકની રાશિ?", "આજનું રાશિફળ?"],
            "panchak_concept": ["પંચકમાં શું ન કરવું?", "આગામી પંચક ક્યારે છે?", "શુભ મુહૂર્ત ક્યારે છે?", "આજના ચોઘડિયા?"],
            "ekadashi_concept": ["આગામી એકાદશી ક્યારે છે?", "એકાદશીના પારણા ક્યારે?", "વ્રતમાં શું ખાવું?", "આજની તિથિ?"],
            "vikram_samvat_concept": ["આજની તિથિ?", "બેસતું વર્ષ ક્યારે છે?", "અધિક મહિનો શું છે?", "ગુજરાતી મહિનાઓ"],
            "abhijit_muhurat_concept": ["આજનું અભિજિત મુહૂર્ત?", "લગ્ન મુહૂર્ત", "આજના ચોઘડિયા?", "રાહુ કાળ શું છે?"],
            "yoga_karana_concept": ["વિષ્ટિ (ભદ્રા) કરણ શું છે?", "આજનો યોગ?", "આજનું કરણ?", "શુભ મુહૂર્ત?"],
        }
        return suggestions_map.get(doc_id, ["ચોઘડિયા એટલે શું?", "રાહુ કાળ શું છે?", "આજની તિથિ?", "આગામી મુહૂર્ત"])

rag_service = RAGService()
