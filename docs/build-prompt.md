# Build Prompt & Tooling Checklist — Gujarati Panchang Calendar App

## Part 1 — Where the Panchang data actually comes from (read this first)

You have two real options. Neither requires you to manually calculate astronomy by hand — both are "automatic," but they trade off differently:

### Option A — Third-party Panchang API (fastest to build, ongoing cost/dependency)
Ready-made services return Tithi, Nakshatra, Yoga, Karana, Choghadiya, Muhurat, sunrise/sunset, etc. as JSON for any date + location — you just call their endpoint from your FastAPI backend and store/cache the result. Current options:
- **DivineAPI** — 28–44+ Panchang endpoints, Swiss Ephemeris–based accuracy, multi-language support, free tier available, part of a larger 300+ endpoint astrology platform.
- **Vedika API** — Panchang/Muhurta/Choghadiya endpoints, claims high-precision ephemeris accuracy, has a free sandbox with mock data plus paid wallet-based plans (~$12/month and up), and even includes an AI chatbot endpoint that can explain Panchang in natural language (worth evaluating against building your own chatbot in Section 11 of the feature spec).
- Both require creating an account and getting an API key — that's a login/credential you'll need to set up before the agent can integrate it.

**Trade-off**: fastest path to an accurate MVP, but you depend on a third party's uptime, pricing changes, and rate limits long-term.

### Option B — Self-hosted calculation (more work upfront, full control, no ongoing API cost)
Compute Panchang yourself using an open astronomical engine:
- **Swiss Ephemeris (`pyswisseph`)** — the same underlying ephemeris data most commercial Panchang APIs (including DivineAPI above) are themselves built on. You'd write the Tithi/Nakshatra/Yoga/Karana/Choghadiya calculation logic once in your Python/FastAPI backend using this library.
- There are also open-source packages already built on top of it (e.g. PHP's Vittix Panchang package) if you ever build a PHP service instead — but since your stack is Python/FastAPI, `pyswisseph` is the direct fit.

**Trade-off**: no recurring API cost or third-party dependency, and you fully own the data — but you (or your agent) have to correctly implement and validate the astronomical formulas, which is real work to get right and test.

**Recommendation for your MVP**: start with **Option A (DivineAPI)** to get an accurate, working app fast and prove the UX — then evaluate switching to Option B once you have real usage and want to cut the recurring API cost. Structure your backend so the Panchang-fetching logic sits behind one internal function/interface either way, so swapping the data source later doesn't require touching the rest of the app.

---

## Part 2 — Tools & Accounts You Need to Log Into Before Building

| Tool | What it's for | Action needed |
|---|---|---|
| **Figma** | Create the actual visual design/mockups from the UI/UX spec, using Dev Mode | Create/log into a Figma account; a paid Dev/Full seat is needed for the local desktop MCP server, but the **remote Figma MCP server** works on all plans (including free) during its current beta |
| **Claude Code** (or Cursor/VS Code+Copilot/Windsurf) | The coding agent that will read your Figma design + backend spec and generate the app code | Log into your chosen agent/editor |
| **GitHub** | Version control, and where your agent will commit code | You already have this — `github.com/Gunavant-07` |
| **DivineAPI** (chosen Panchang data source) | Panchang data source | Sign up, get an API key from their developer dashboard — verify Gujarati language output before committing to production |
| **Firebase Console** | Notification delivery only (FCM) | Log into Firebase, create a new project — used for push notifications, not data storage |
| **MongoDB Atlas** | Single database for all app data: Panchang/festival/muhurat master data plus user reminders (see Section 13 of the feature spec) | Create account, free-tier cluster to start |
| **Hosting (Render/Railway/AWS)** | Deploy the FastAPI backend | Create an account, connect your GitHub repo |
| **Google Play Console** | Publish the Android app | One-time developer registration fee |
| **Anthropic API or Hugging Face** | Powers the "Ask Panchang" chatbot's language understanding | Get an API key from whichever you choose |

---

## Part 3 — How Figma Design Flows Into the App (the pipeline you asked about)

1. **Design in Figma** following the UI/UX spec (colors, type, components, the diary page-flip screens) — build it as proper Figma frames/components with named color & text **variables** matching the token table (Deep Maroon, Marigold Saffron, etc.), not just visually-matching hex values pasted per-shape. Naming them as variables is what makes step 3 below work well.
2. **Turn on Figma's Dev Mode** on the file, and connect the **Figma MCP server** (Figma's official integration — works with Claude Code, Cursor, VS Code, and others via the Model Context Protocol). This exposes your frames' exact layout, spacing, typography, and color-token data to the coding agent as structured data — not just a flat screenshot the agent has to guess from.
3. **Select a frame in Figma → copy its link → paste it to your coding agent** along with the build prompt below. The agent reads the real structure/tokens and generates code that references your actual design tokens (matching the "global colors" approach from Section 2 of the design doc) instead of inventing its own hardcoded values.
4. Repeat frame-by-frame (Home, Calendar, Day Detail, Choghadiya, Muhurat, Rashi, Festivals, Reminders, Chatbot, Settings) as you build each screen.

---

## Part 4 — The Actual Prompt to Give Your Coding Agent

Copy everything in the box below into your agent (Claude Code, Cursor, etc.), and **attach/paste in the two spec files you already have** — `gujarati-calendar-app-spec.md` (features/tech stack) and `gujarati-calendar-ui-ux-design.md` (design system) — as context before or alongside this prompt.

```
I'm building a cross-platform Gujarati Panchang Calendar app. I'm attaching two
specification files:
1. gujarati-calendar-app-spec.md — full feature list, data model, notification
   logic, chatbot architecture, and tech stack decisions
2. gujarati-calendar-ui-ux-design.md — the complete design system: color tokens,
   typography, the diary-style page-flip month navigation, screen-by-screen
   component breakdown, and responsive behavior across mobile/tablet/desktop

Follow both documents exactly as the source of truth for features and design —
do not invent new screens, colors, or flows that aren't in them.

Tech stack to use:
- Backend: Python + FastAPI
- Panchang data source: DivineAPI (Swiss Ephemeris–based, 28-44+ Panchang endpoints)
  [insert your DivineAPI key here] wrapped behind a single internal service
  function, so the data source can be swapped later without touching the rest
  of the app
- Mobile app: Kotlin (native Android)
- Data storage: MongoDB for all app data — Panchang/festival/muhurat master
  data plus user reminders and settings — accessed only through the FastAPI
  backend, never queried directly from the client app. FCM (Firebase Cloud
  Messaging) is used separately, purely for push notification delivery, since
  MongoDB has no notification-sending capability of its own. As described in
  Section 13 of the feature spec.
- Chatbot: LangChain/LangGraph agent using tool-calling against the Panchang
  backend for factual questions (Tithi/Choghadiya/holidays), and a
  FAISS-based RAG path only for explanatory/conceptual questions — do not let
  the chatbot answer date/time-sensitive facts from its own knowledge, always
  route those through the backend tool call

Design implementation rules:
- All colors and type styles must reference named tokens (CSS variables /
  Color.kt constants / Figma variables) — never hardcode a hex value directly
  in a screen or component file, so a single token change propagates everywhere
- Read the connected Figma file via the Figma MCP server for exact spacing,
  component structure, and token values for each screen before generating its
  code — don't guess from memory or a screenshot
- Implement the diary page-flip month transition exactly as specified: a flat
  slide + shadow + gold page-edge line (not a literal 3D page curl), ~280–320ms
  eased transition, with a reduced-motion fallback to a simple cross-fade

Build order:
1. FastAPI backend with the Panchang data integration (Option A/B from above)
2. Android app: Home + Calendar (with page-flip) + Day Detail screens
3. Choghadiya + Muhurat screens
4. MongoDB reminders storage + FCM/local notifications
5. Festivals & Holidays screen with Hindu/Jain toggle
6. Rashi screen
7. Chatbot (tool-calling first, RAG second)
8. Settings

Ask me clarifying questions before making any assumption not covered in the
two attached spec files.
```

---

## Part 5 — A Note on Trusting Panchang Data

Whichever data source you choose (Option A or B), spot-check its output against a well-known printed/published Gujarati Panchang or a trusted site for a handful of real dates before launch. Panchang timing edge cases (a Tithi that starts/ends mid-day, regional calculation variations) are exactly the kind of detail where a wrong date (like a mismatched Ekadashi) damages user trust fast in this category of app — so this validation step is worth doing manually once, even though the rest of the pipeline is automated.
