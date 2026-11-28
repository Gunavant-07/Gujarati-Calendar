# Gujarati Panchang Calendar App — Full Feature Specification

## 1. Core Concept
A cross-platform (Android + iOS + Web) Gujarati Panchang & Calendar app that shows daily astrological/religious details, festival dates, custom reminders, and yearly calendar views — built for daily-use audiences (a strong AdMob/AdSense traffic niche).

---

## 2. Core Data Modules (the "Panchang" engine)

Every date needs these five core Panchang elements calculated:

| Element | What it shows |
|---|---|
| **Tithi** (તિથિ) | Lunar day (Sud/Vad Ekam, Bij, Trij... Punam/Amas), with start & end time |
| **Vaar** (વાર) | Weekday (with planetary lord — Ravivar, Somvar, etc.) |
| **Nakshatra** (નક્ષત્ર) | Lunar mansion, with start/end time |
| **Yoga** (યોગ) | 27 yogas (Vishkambha, Priti, etc.) |
| **Karana** (કરણ) | Half-tithi division |

Additional daily astronomical data:
- Sunrise / Sunset time (location-based)
- Moonrise / Moonset time
- **Choghadiya** — Day Choghadiya (7 slots) + Night Choghadiya (7 slots), each labeled Shubh/Amrut/Labh/Char/Kaal/Rog/Udveg with start-end time
- **Rahu Kaal, Yamaganda, Gulika Kaal** timings
- **Abhijit Muhurat** timing
- **Hindu month & Vikram Samvat year** (Gujarati calendar uses Amanta system — new month starts day after Amas)
- **Ritu** (season) and **Ayana** (Uttarayan/Dakshinayan)

---

## 3. Rashi (Zodiac) Section
- 12 Rashi list with daily/weekly/monthly horoscope text (can start with static/templated content, later plug an astrology API)
- Rashi-wise: lucky color, lucky number, lucky day
- Rashi finder by birth date/nakshatra
- Optional: match-making (Guna Milan) as a premium feature later

---

## 4. Muhurat (Auspicious Timing) Section
Dedicated section listing upcoming auspicious dates/times for:
- Marriage (Lagna Muhurat)
- Griha Pravesh (housewarming)
- Vehicle/property purchase
- New business/shop opening
- Naming ceremony, Mundan, Engagement
- Travel (Yatra Muhurat)

Each with a filter: "Show me next 30/60/90 days of muhurats for [event type]"

---

## 5. Festivals & Holidays
- **Hindu/Gujarati festivals**: Navratri, Diwali (all 5 days separately), Uttarayan, Holi, Raksha Bandhan, Janmashtami, Ganesh Chaturthi, Ekadashi (every month), Purnima/Amavasya, regional Gujarati festivals (Chhath, Akshaya Tritiya, etc.)
- **Jain festivals** (large Gujarati audience overlap): Paryushan, Mahavir Jayanti, Diwali (Jain calendar variant)
- **Government/Bank holidays** — national + Gujarat state-specific
- **Vrat/Upvas days** — Ekadashi, Pradosh, Sankashti Chaturthi, Pradosh Vrat, etc.
- Toggle in settings: Hindu / Jain / Both

---

## 6. Notifications & Reminders System
Two categories:

**A. System-generated (automatic)**
- Daily Panchang notification each morning
- Festival/holiday reminders (1 day before + day-of)
- Choghadiya alerts ("Shubh Choghadiya starts in 10 min") — opt-in
- Ekadashi/Vrat day reminders

**B. User-generated (personal)**
- Add custom event: Birthday, Anniversary, Death anniversary (Shraddh — important, recurs by Tithi not solar date), custom reminders
- User picks: solar date reminder (recurs every year same Gregorian date) OR Tithi-based reminder (recurs every year same Tithi — critical for Shraddh/death anniversaries in Gujarati culture, since these are tracked by Tithi not date)
- Reminder lead time: same day / 1 day before / 3 days before / custom
- Recurring reminder types: Yearly, Monthly (e.g. "every Sud Ekam"), Weekly, One-time

---

## 7. Calendar Views
- **Month view**: grid with Gujarati date + English date on each cell, color-coded (festival = red, vrat = orange, normal = default)
- **Year view**: 12-month mini-grid, scrollable, jump-to-month
- **Day detail view**: full Panchang breakdown when a date is tapped
- **List/Agenda view**: upcoming events & festivals in a scrollable list
- Date conversion tool: Gregorian ↔ Vikram Samvat/Gujarati date converter (standalone utility, popular search feature)

---

## 8. App Menu Structure (suggested)

```
Home (Today's Panchang summary + Choghadiya widget)
├── Calendar (Month/Year view)
├── Panchang (detailed daily breakdown)
├── Choghadiya (day/night table)
├── Muhurat (filterable upcoming auspicious times)
├── Rashi (horoscope + rashi tools)
├── Festivals & Holidays (list, filterable by type)
├── My Reminders (user's saved birthdays/events/vrat)
├── Date Converter
├── Settings
│   ├── Language (Gujarati/Hindi/English)
│   ├── Calendar system (Hindu/Jain)
│   ├── Location (for sunrise/sunset accuracy)
│   ├── Notification preferences
│   └── Theme (light/dark)
└── Share / Widget settings
```

---

## 9. "All device" support — technical approach
Since you know Kotlin/Java (Android) and Python/Flask/FastAPI already:

- **Best cross-platform route**: Flutter (single codebase → Android + iOS + Web + Desktop). Steeper new learning curve but biggest payoff for "all device."
- **Faster route using your current skills**: Native Android (Kotlin) first to launch fast and start AdMob revenue, then a companion web version (React/Next.js) reusing the same backend API.
- **Backend**: Build the Panchang calculation engine once in Python (FastAPI) as a REST API — both the Android app and web app call the same API. This avoids recalculating astronomy logic per platform.
- **Panchang calculation**: Requires accurate lunar/solar astronomical calculations (Swiss Ephemeris library — `pyswisseph` in Python — is the standard open-source approach used by most Panchang apps/sites).
- **Widget support**: Android home-screen widget showing today's Tithi + Choghadiya is a high-value feature for daily engagement (and repeat ad impressions).

---

## 10. Monetization Fit (ties to your AdSense project goal)
- Daily-use religious/utility apps have strong repeat visits → good for AdMob banner + interstitial ads
- Natural premium upsell later: ad-free version, personalized Kundali/matchmaking, priest booking, e-puja ordering
- Web version can carry AdSense display ads on high-traffic pages (festival date lookups, date converter tool rank well in search)

---

## 11. Gujarati Chatbot (Ask Panchang) — In-App Assistant

Users can type/speak a question in Gujarati (or English/Hinglish) like:
- "આજની તિથિ શું છે?" (What's today's Tithi?)
- "આ મહિનામાં એકાદશી ક્યારે છે?" (When is Ekadashi this month?)
- "Is Sunday a bank holiday?"
- "શ્રેષ્ઠ મુહૂર્ત ક્યારે છે ઘર ખરીદવા માટે?" (Best muhurat to buy a house?)
- "What does Vishkambha Yoga mean?"

There are actually **two different problem types** here, and mixing them up is the most common mistake:

### Type A — Factual/data lookup (Tithi, Choghadiya, holiday, muhurat, "today/this week/this month")
These are **not** RAG problems — they're structured queries against your Panchang backend (the same FastAPI service from Section 9). Don't retrieve from documents for these; retrieve from your database/API.

Recommended architecture:
1. **Intent + slot extraction** — use an LLM call (or a lightweight classifier) to turn the user's message into structured intent + parameters, e.g.:
   `{"intent": "get_tithi", "date": "today"}` or `{"intent": "next_muhurat", "event_type": "griha_pravesh", "range_days": 60}`
2. **Function calling / tool-use** — this is the natural fit for LangChain/LangGraph agents you already know: define tools like `get_panchang(date)`, `get_next_holiday()`, `get_muhurat(event_type, days)`, `get_choghadiya(date)` that call your backend API directly.
3. **LLM formats the final answer** in Gujarati/English using the tool's returned data — the LLM never invents the Tithi/date itself, it only phrases the API's real output. This avoids hallucinated dates, which is critical for a religious/utility app (wrong Ekadashi date = real trust damage).

### Type B — Explanatory/conceptual questions ("what is Choghadiya," "why is Rahu Kaal inauspicious," "meaning of Vishkambha Yoga")
This **is** a good RAG use case:
- Build a small knowledge base (Gujarati + English articles/glossary you write or curate) on Panchang concepts, festival significance, Vrat rules, etc.
- Chunk → embed → store in a vector DB (FAISS/ChromaDB, both of which you already know)
- Standard retrieve → augment → generate flow for these conversational/explanatory queries

### Routing between the two
A simple LangGraph router node classifies each incoming query as "data lookup" (Type A → tool-calling path) vs "explanation" (Type B → RAG path) before deciding which path to run. This is a clean fit for LangGraph's graph-based branching, which you've already used.

### Practical notes
- Support Gujarati script input/output plus Gujarati-in-Roman-script (common typing habit) — test both.
- Keep a hard rule: for any date/time-sensitive fact, the answer must come from a tool call, never from the LLM's own "knowledge," since panchang timings are location- and date-specific and change daily.
- Start with text chat; voice input (Gujarati speech-to-text) is a good v2 feature once the text flow is solid.

---

## 12. Tools & Technologies Stack

Mapped to what you already know vs what's new to learn for this project.

### Already in your toolkit (from your current skillset)
| Layer | Technology | Use in this app |
|---|---|---|
| Backend API | **Python + FastAPI** | Panchang calculation engine, serves all clients |
| Android app | **Kotlin, Java** | Native Android build (fastest path to launch) |
| Data storage | **MongoDB** | User reminders, saved events, and Panchang/festival/muhurat master data — single database for all app data (see Section 13) |
| Push notification delivery | **Firebase Cloud Messaging (FCM)** | Notification delivery only — MongoDB stores the data, FCM just delivers the alert to the device (see Section 13) |
| Chatbot brain | **LangChain / LangGraph** | Agent orchestration, tool-calling, routing between data-lookup and RAG paths |
| Chatbot knowledge base | **FAISS / ChromaDB** | Vector store for the "explanatory questions" RAG path |
| Chatbot LLM | **Hugging Face models** (or Anthropic/OpenAI API) | Language understanding + Gujarati response generation |
| Database | **MongoDB** | Structured festival/holiday/muhurat master data, plus user reminders (see Section 13) |
| Ingredient-style detection experience | **YOLO** (from RecipeGenie) | Not directly reused here, but same computer-vision skill could power a "scan a printed calendar/almanac page" OCR feature later if you want it |

### New/additional for this project
| Layer | Technology | Why |
|---|---|---|
| Astronomical calculation | **Swiss Ephemeris (pyswisseph)** | Industry-standard library for accurate Tithi/Nakshatra/sunrise-sunset math — this is the core engine, worth learning properly |
| Cross-platform UI (if going "all device" from one codebase) | **Flutter (Dart)** | Single codebase → Android, iOS, Web, Desktop |
| Web frontend (if going native-first instead) | **React / Next.js** | Reuses your JavaScript knowledge, calls the same FastAPI backend |
| Push notifications | **Firebase Cloud Messaging (FCM)** | Works with Firebase you already use; handles both local & server-triggered reminders |
| Local device notifications | **Android WorkManager / AlarmManager** | For offline-reliable Choghadiya/Tithi reminders that don't depend on internet |
| Speech-to-text (v2 voice chatbot) | **Google Speech-to-Text API** or **Whisper (Hugging Face)** | Gujarati voice input support |
| Hosting for backend | **Render / Railway / AWS EC2** (any Python-friendly host) | Deploy the FastAPI Panchang service |
| App analytics | **Firebase Analytics** | Track which features (Choghadiya, Muhurat, Chatbot) get used most |
| Monetization SDK | **Google AdMob** (mobile) | Matches your AdSense-project goal, mobile equivalent |
| Version control / CI | **GitHub + GitHub Actions** | You already use GitHub; add basic CI for build/test on push |

### Suggested "if I had to pick one stack" path (fastest to MVP given your background)
Kotlin (Android) + FastAPI/Python (backend + Panchang engine + Swiss Ephemeris) + MongoDB (all app data) + FCM (notification delivery only) + LangChain/LangGraph (chatbot) → then Flutter or React/Next.js web version once the Android MVP proves the API works.

---

## 13. Where MongoDB Is Used In This App

MongoDB is your single database, holding two kinds of data:

**1. Panchang/festival/muhurat master data** (server-side, backend-owned)
- Precomputed daily Panchang tables (Tithi, Choghadiya, etc. — either cached from DivineAPI or self-computed)
- Festival/holiday calendar (Hindu + Jain)
- Muhurat data by event type
- Chatbot conversation logs
- Accessed from your FastAPI backend via `pymongo`/`motor`
- Good fit here because these are structured, heavily-filtered datasets — e.g. "all Ekadashi dates between X and Y," "all Griha Pravesh muhurats in the next 90 days" — and MongoDB's flexible querying and full-text search handle this well, including across years of data

**2. User-facing data** (per-user, app-owned)
- User's saved reminders (birthdays, Shraddh/Tithi-based events, custom reminders)
- User settings/preferences (language, Hindu/Jain toggle, notification prefs)
- Each document keyed by a user/device ID; the Android app calls your FastAPI backend (not MongoDB directly) to read/write this data — MongoDB sits behind your API, it's never queried straight from the client app

**What MongoDB does *not* cover — and what still needs Firebase (or an alternative)**
- **Push notification delivery**: MongoDB has no mechanism to send a notification to a device. Your backend still needs **FCM** (or OneSignal/AWS SNS as alternatives) purely to deliver the "Shubh Choghadiya starts in 10 min" or "Ekadashi tomorrow" alert — the reminder's *data* lives in MongoDB, but the *delivery* is a separate service. Flow: your backend reads the due reminder from MongoDB → calls FCM's API with the device token → FCM pushes the notification.
- **Local, offline-reliable reminders** (e.g. Choghadiya alerts that must fire even with no internet): still use Android's native **WorkManager/AlarmManager**, scheduled locally on the device — this doesn't touch MongoDB or FCM at all once scheduled.
- **Auth**, if you add cross-device login later: MongoDB can store user accounts, but you'd typically still want a dedicated auth provider (Firebase Auth, or a library like Auth0) rather than hand-rolling password/session security yourself.

**MVP recommendation:** MongoDB for all data (Sections above), FCM for notification delivery only, and native Android scheduling for offline-reliable local alerts. This drops Firestore from the stack entirely while keeping the one piece (FCM) that has no MongoDB equivalent.

---

## Suggested build order
1. Panchang calculation backend (Python + Swiss Ephemeris) — the hardest, most valuable part
2. Android app: Home + Panchang + Calendar view (MVP)
3. Choghadiya + Muhurat sections
4. Reminders/notifications (local notifications first, no server needed)
5. Festivals database (can be pre-loaded JSON, updated yearly)
6. Rashi/horoscope section
7. Web version once Android MVP is stable and API is proven
8. Chatbot v1: tool-calling agent over your existing Panchang API (Type A queries only)
9. Chatbot v2: add RAG knowledge base for explanatory questions + Gujarati voice input
