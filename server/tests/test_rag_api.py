import pytest
from httpx import AsyncClient, ASGITransport
from app.main import app
from app.services.chat_router import chat_router

@pytest.mark.anyio
async def test_router_classification():
    """Verify router distinguishes between Type A (factual data) and Type B (conceptual RAG)."""
    # Type B Conceptual queries
    assert chat_router.classify_query("ચોઘડિયા એટલે શું?") == "type_b_rag"
    assert chat_router.classify_query("રાહુ કાળ શું છે?") == "type_b_rag"
    assert chat_router.classify_query("પંચક એટલે શું?") == "type_b_rag"
    assert chat_router.classify_query("What is Abhijit Muhurat?") == "type_b_rag"
    assert chat_router.classify_query("એકાદશી વ્રતનું મહત્વ જણાવો") == "type_b_rag"

    # Type A Factual queries
    assert chat_router.classify_query("આજની તિથિ શું છે?") == "type_a_lookup"
    assert chat_router.classify_query("આજના ચોઘડિયા") == "type_a_lookup"
    assert chat_router.classify_query("દિવાળી ક્યારે છે?") == "type_a_lookup"
    assert chat_router.classify_query("લગ્ન મુહૂર્ત") == "type_a_lookup"
    assert chat_router.classify_query("સિંહ રાશિ આજનું રાશિફળ") == "type_a_lookup"

@pytest.mark.anyio
async def test_rag_choghadiya_explanation():
    """Verify RAG returns detailed explanation for Choghadiya with knowledge base citation."""
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        response = await client.post(
            "/api/v1/chat",
            json={"message": "ચોઘડિયા એટલે શું?", "session_id": "test_rag_1"}
        )
        assert response.status_code == 200
        data = response.json()
        assert data["intent_detected"] == "conceptual_rag"
        assert data["tool_used"] == "rag_knowledge_base"
        assert "પંચાંગ જ્ઞાનકોશ" in data["source_caption"]
        assert "અમૃત" in data["reply"]
        assert "શુભ" in data["reply"]
        assert len(data["suggested_chips"]) > 0

@pytest.mark.anyio
async def test_rag_rahu_kaal_explanation():
    """Verify RAG explains Rahu Kaal rules and timings."""
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        response = await client.post(
            "/api/v1/chat",
            json={"message": "રાહુ કાળ શું છે અને કેમ અશુભ મનાય છે?", "session_id": "test_rag_2"}
        )
        assert response.status_code == 200
        data = response.json()
        assert data["intent_detected"] == "conceptual_rag"
        assert "રાહુ" in data["reply"]
        assert "૯૦ મિનિટ" in data["reply"] or "અશુભ" in data["reply"]

@pytest.mark.anyio
async def test_rag_panchak_explanation():
    """Verify RAG explains Panchak constellations and traditional prohibitions."""
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        response = await client.post(
            "/api/v1/chat",
            json={"message": "પંચક એટલે શું?", "session_id": "test_rag_3"}
        )
        assert response.status_code == 200
        data = response.json()
        assert data["intent_detected"] == "conceptual_rag"
        assert "પંચક" in data["reply"]
        assert "નક્ષત્ર" in data["reply"]
