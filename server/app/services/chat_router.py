"""LangGraph Router for Panchang Chatbot: Dispatches between Type A (Factual Tools) and Type B (RAG Knowledge Base)."""

import re
from typing import Dict, List, Optional, Any, TypedDict
from langgraph.graph import StateGraph, END

from app.services.rag_service import rag_service

class AgentState(TypedDict):
    message: str
    lower_msg: str
    language: str
    query_type: str  # "type_a_lookup" | "type_b_rag" | "greeting"
    intent: Optional[str]
    reply: Optional[str]
    source_caption: Optional[str]
    tool_used: Optional[str]
    suggested_chips: List[str]

class ChatRouter:
    """Classifies user intent and routes between Tool-calling (Type A) and RAG (Type B) paths."""

    # Keywords that signal conceptual / explanatory questions (Type B)
    EXPLANATORY_INDICATORS = [
        "શું છે", "શું હોય", "એટલે શું", "કેમ", "શા માટે", "મહત્વ", "નિયમ", "નિયમો", "વિધિ",
        "અર્થ", "શાસ્ત્ર", "માહિતી", "what is", "meaning of", "why is", "why", "significance",
        "rules of", "explain", "how does", "tell me about", "kya che", "shu che", "etle shu"
    ]

    # Specific conceptual topic triggers
    CONCEPTUAL_TOPICS = [
        "પંચક", "panchak", "અભિજિત", "abhijit", "કરણ", "karana", "યોગ", "yoga",
        "વિષ્ટિ", "ભદ્રા", "bhadra", "સુદ અને વદ", "શુક્લ પક્ષ", "કૃષ્ણ પક્ષ"
    ]

    # Keywords that signal factual data lookups (Type A)
    FACTUAL_INDICATORS = [
        "આજ", "આજે", "આજની", "આજના", "આવતીકાલ", "કાલે", "કાલની", "ગઈકાલ",
        "તારીખ", "ક્યારે છે", "ક્યા વારે", "today", "tomorrow", "yesterday", "when is",
        "date of", "time of", "schedule", "timing"
    ]

    def __init__(self):
        self.graph = self._build_graph()

    def classify_query(self, message: str) -> str:
        """Classify message as 'greeting', 'type_b_rag', or 'type_a_lookup'."""
        clean = message.strip()
        lower = clean.lower()

        # Greetings
        if lower in ["hi", "hello", "hey", "નમસ્તે", "નમસ્કાર", "જય શ્રી કૃષ્ણ", "પ્રણામ", "help", "kem cho"]:
            return "greeting"

        # Explicit definitional phrases (Definition / Meaning of something)
        has_definitional = any(d in lower for d in [
            "એટલે શું", "etle shu", "what is", "meaning of", "explain", "શા માટે", "કેમ અશુભ",
            "મહત્વ", "significance", "નિયમો", "નિયમ", "rules", "વિશે જણાવો"
        ])

        # Temporal anchors indicating live data request
        has_temporal = any(f in lower for f in [
            "આજ", "આજે", "આજની", "આજના", "આજનું", "આવતીકાલ", "કાલે", "કાલની", "ગઈકાલ",
            "today", "tomorrow", "yesterday", "હાલ", "ચાલુ"
        ])

        # If it asks for today's / tomorrow's fact (e.g. "આજની તિથિ શું છે?"), it is Type A
        if has_temporal and not has_definitional:
            return "type_a_lookup"

        # Date lookup like "ક્યારે છે" (When is...) is Type A
        if ("ક્યારે છે" in lower or "when is" in lower or "તારીખ" in lower) and not has_definitional:
            return "type_a_lookup"

        # If definitional or conceptual topic is asked, route to Type B RAG
        is_concept_topic = any(topic in lower for topic in self.CONCEPTUAL_TOPICS)
        if has_definitional or is_concept_topic or "શું છે" in lower or "shu che" in lower:
            return "type_b_rag"

        # Default fallback
        return "type_a_lookup"

    def _build_graph(self):
        workflow = StateGraph(AgentState)

        # 1. Router Node
        def router_node(state: AgentState) -> Dict[str, Any]:
            q_type = self.classify_query(state["message"])
            return {"query_type": q_type}

        # 2. Type B RAG Node
        async def rag_node(state: AgentState) -> Dict[str, Any]:
            reply, source, chips = await rag_service.answer_conceptual_query(
                state["message"],
                language=state.get("language", "gu")
            )
            return {
                "reply": reply,
                "source_caption": source,
                "intent": "conceptual_rag",
                "tool_used": "rag_knowledge_base",
                "suggested_chips": chips
            }

        workflow.add_node("router", router_node)
        workflow.add_node("rag_node", rag_node)

        # Conditional branching from router
        def route_decision(state: AgentState) -> str:
            if state["query_type"] == "type_b_rag":
                return "rag_node"
            return END

        workflow.set_entry_point("router")
        workflow.add_conditional_edges("router", route_decision, {
            "rag_node": "rag_node",
            END: END
        })
        workflow.add_edge("rag_node", END)

        return workflow.compile()

chat_router = ChatRouter()
