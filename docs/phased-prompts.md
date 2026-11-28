# Phased Build Prompts — Token-Efficient Version

## Why this approach saves tokens

The single giant prompt from before works, but it re-explains the entire project every time you use it — expensive if you're re-pasting it across many sessions. Two changes fix this:

1. **Put the spec files in your project folder once, reference them by path — don't repaste their content into chat.** If your agent is Claude Code (or any agent that can read local files), it only spends tokens reading a file when a step actually needs it, not every single message.
2. **Work in small, scoped phases.** Each phase below only touches 1–2 screens/features. The agent doesn't need to hold the whole app in context to do one phase well, and you get a working checkpoint after each one — so if you run low on budget mid-project, you still have a usable partial app, not a half-finished tangle.

## One-time setup (do this once, not per session)

```
1. Create a project folder, e.g. gujarati-panchang-app/
2. Inside it, add a /docs folder containing:
   - docs/feature-spec.md       (your gujarati-calendar-app-spec.md)
   - docs/design-spec.md        (your gujarati-calendar-ui-ux-design.md)
3. If using Claude Code, create a CLAUDE.md file in the project root with:

   # Project Memory
   This is the Gujarati Panchang Calendar app.
   Full feature spec: docs/feature-spec.md
   Full design spec: docs/design-spec.md
   Always check these two files before making feature or design decisions.
   Do not repeat their content back to me — just follow them.
   Tech stack: Kotlin (Android) + FastAPI (Python backend) + MongoDB +
   FCM (notifications only) + DivineAPI (Panchang data) + LangChain/LangGraph
   (chatbot).
```

Claude Code automatically reads `CLAUDE.md` at the start of a session without you re-pasting anything — this alone removes the biggest repeated cost.

---

## Phase-by-phase prompts

Run these **one at a time**, in order. Start a new prompt only after the previous phase is working and committed to Git — don't queue them all up at once.

### Phase 1 — Design tokens & theme setup (no screens yet)
```
Read docs/design-spec.md, Section 2 (Design Tokens) only.
Set up the color and typography tokens as reusable constants for [Kotlin
Compose Color.kt / CSS variables / Flutter AppColors — pick the one matching
your stack]. Don't build any screens yet — just the token file(s), so every
future screen can reference them instead of hardcoding hex values.
```

### Phase 2 — Home screen (static, no live data)
```
Read docs/design-spec.md Section 4.1 (Home) only.
Build the Home screen UI using the tokens from Phase 1. Use placeholder/mock
data for the Panchang summary card and upcoming festivals strip — no backend
calls yet. Focus only on layout and components matching the spec.
```

### Phase 3 — Calendar month view + page-flip navigation
```
Read docs/design-spec.md Sections 3 and 4.2 only.
Build the Calendar screen: month grid with mock date data, plus the diary
page-flip transition exactly as specified (flat slide + shadow + gold
page-edge line, ~280-320ms eased, reduced-motion fallback to cross-fade).
Still no backend — use mock data for which dates have festivals/vrat.
```

### Phase 4 — Day Detail panel
```
Read docs/design-spec.md Section 4.3 only.
Build the Day Detail bottom sheet / side panel with the full Panchang table
and the Choghadiya timeline-strip component, using mock data. Wire it to
open when a date cell in the Phase 3 calendar is tapped.
```

### Phase 5 — Backend: Panchang API integration (no UI work this phase)
```
Read docs/feature-spec.md Sections 2 and 13 only.
Build the FastAPI backend service that calls DivineAPI for a given date +
location and returns the Panchang data (Tithi, Nakshatra, Yoga, Karana,
Choghadiya, sunrise/sunset) as clean JSON. Wrap the DivineAPI call behind one
internal function so the data source can be swapped later. Include basic
caching in MongoDB so the same date/location isn't re-fetched from DivineAPI
every time.
```

### Phase 6 — Connect Home + Calendar + Day Detail to the real backend
```
Replace the mock data in the Home, Calendar, and Day Detail screens (Phases
2-4) with real calls to the FastAPI backend from Phase 5. No new UI — just
wiring existing screens to real data.
```

### Phase 7 — Choghadiya & Muhurat screens
```
Read docs/design-spec.md Sections 4.4 and 4.5, and docs/feature-spec.md
Section 4 only.
Build these two screens, connected to the Phase 5 backend (add a Muhurat
endpoint to the backend if DivineAPI doesn't already return filterable
muhurat data in the format you need).
```

### Phase 8 — Reminders (MongoDB storage + notifications)
```
Read docs/feature-spec.md Sections 6 and 13 only.
Build the "My Reminders" screen (docs/design-spec.md Section 4.8) and the
backend endpoints to create/list/delete reminders in MongoDB. Support both
solar-date and Tithi-based recurrence. Wire up FCM for push delivery and
Android WorkManager/AlarmManager for offline-reliable local alerts.
```

### Phase 9 — Festivals & Holidays screen
```
Read docs/design-spec.md Section 4.7 and docs/feature-spec.md Section 5 only.
Build this screen with the Hindu/Jain toggle, backed by a festivals
collection in MongoDB (seed it with a year of data as a one-time script).
```

### Phase 10 — Rashi screen
```
Read docs/design-spec.md Section 4.6 and docs/feature-spec.md Section 3 only.
Build this screen with static/templated horoscope content for now.
```

### Phase 11 — Chatbot, Type A only (factual lookups)
```
Read docs/feature-spec.md Section 11 only.
Build the LangGraph tool-calling chatbot that answers Tithi/Choghadiya/
holiday/muhurat questions by calling the Phase 5 backend — no RAG yet. Build
the chat UI per docs/design-spec.md Section 4.9.
```

### Phase 12 — Chatbot, Type B (RAG for explanatory questions)
```
Read docs/feature-spec.md Section 11 only.
Add the FAISS-based RAG path for conceptual questions ("what is Choghadiya"
etc.) and the router node that decides which path (Phase 11 vs this one)
handles each incoming question.
```

### Phase 13 — Settings screen + polish
```
Read docs/design-spec.md Section 4.10 and Sections 6-7 (accessibility/motion)
only.
Build Settings, then do a pass across all screens checking: reduced-motion
respected, focus states visible, contrast ratios met, no hardcoded colors
outside the token files from Phase 1.
```

---

## Extra token-saving habits while running these

- **Start a fresh chat/session for each phase** where possible — old phases' back-and-forth doesn't need to stay in context once that phase is committed.
- **Say "read only Section X" explicitly**, like the prompts above do — this stops the agent from re-reading the entire spec file every time.
- **Commit to Git after each phase.** If a later session runs out of budget mid-phase, you lose at most one phase's work, not the whole project.
- **Avoid "review everything and refactor" requests mid-project** — these force the agent to read your whole codebase, which is the most expensive kind of request. Save broad reviews for natural milestones (e.g., after Phase 6, after Phase 13).
- If a phase's response gets cut off or seems incomplete, ask specifically **"finish Phase X"** rather than repeating the full phase prompt — cheaper and keeps it focused on just the missing piece.
