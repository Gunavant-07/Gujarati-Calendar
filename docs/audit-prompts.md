# Project Audit Prompts — For an Already-Built Local Folder

Use these when you open your local project folder in your coding agent (Claude Code, Codex, etc.) and the agent did all the actual building. The goal here is different from the earlier build prompts: these are for **understanding, verifying, and catching problems** in code you didn't personally write — so you're not just trusting a black box.

Run these roughly in order. Each one is scoped small on purpose, same reasoning as the phased build prompts (saves tokens, keeps each check focused).

---

## Step 1 — Get an honest map of what actually exists

```
List every file and folder in this project, grouped by what part of the app
they belong to (backend/Panchang API, Android UI screens, MongoDB models,
notifications, chatbot, config/tokens). For each group, give a one-line
summary of what it does. Don't explain the code line-by-line yet — just the
map.
```

This alone tells you if something from the spec is missing entirely before you spend time on deeper review.

---

## Step 2 — Compare against the feature spec

```
Read docs/feature-spec.md fully. Then go through this codebase and tell me,
section by section of that document: what's implemented, what's partially
implemented, and what's missing entirely. Be specific about which files
correspond to which section — don't just say "done," point to the file.
```

---

## Step 3 — Compare against the design spec

```
Read docs/design-spec.md fully. Then check the UI code against it and tell
me: are the color/type tokens from Section 2 actually used everywhere, or
are there hardcoded hex values anywhere in the screen files? Are the
screens in Section 4 all present? Is the diary page-flip transition
(Section 3) implemented as specified, or is it a placeholder/simplified
version?
```

This directly checks the "global colors" concern from earlier — whether the token system was actually followed or just described.

---

## Step 4 — Backend/Panchang integration check
```
Show me the file(s) that call the DivineAPI Panchang service. Explain: what
happens if that API call fails or times out — does the app show an error,
crash, or silently show wrong data? Is the response cached in MongoDB as
specified, or does every request hit DivineAPI fresh?
```

This matters a lot for a religious/utility app — a silent failure showing wrong Tithi data is worse than a visible error.

---

## Step 5 — Data storage check (MongoDB/FCM split)
```
Show me where reminders are stored and where notifications are sent from.
Confirm: is MongoDB actually being used for storage, and is FCM only used
for sending the notification (not storing any reminder data itself)? Is
there any leftover Firebase/Firestore code that should have been removed?
```

---

## Step 6 — Chatbot correctness check (the important safety one)
```
Show me how the chatbot answers a factual question like "what's today's
Tithi." Trace it end to end: does the answer come from an actual tool call
to the backend, or could the LLM be generating/guessing the date itself in
any code path? I need to be certain there's no path where it hallucinates a
Panchang fact.
```

---

## Step 7 — Notification reliability check
```
Show me how Tithi-based recurring reminders (e.g. Shraddh/death anniversary,
which recur by lunar date not solar date) are calculated. Walk me through
what happens for a reminder set this way — is the recurrence logic actually
implemented, or does it only support solar-date recurrence?
```

---

## Step 8 — Security/config check
```
Scan this project for any hardcoded API keys, database connection strings,
or credentials committed directly in code (DivineAPI key, MongoDB URI, FCM
credentials). Anything hardcoded should move to environment variables /a
.env file that is git-ignored. Show me anything you find and fix it.
```

This is worth running even if you trust the agent's work — hardcoded secrets in a public GitHub repo (`github.com/Gunavant-07`) is a real, common, easy-to-miss mistake.

---

## Step 9 — Ask for a plain-English walkthrough of one flow at a time
```
Walk me through, in plain English, exactly what happens from the moment a
user opens the app to seeing today's Panchang on the Home screen — which
files are involved, in what order, and where the data comes from at each
step.
```

Repeat this same prompt for other flows once you're comfortable with the first: adding a reminder, receiving a Choghadiya notification, asking the chatbot a question. This is the single best way to actually learn what your own app does, one flow at a time, without reading raw code yourself.

---

## Step 10 — Only after Steps 1–9 look good: ask for fixes
```
Based on everything found in the previous checks, fix [specific issue] only.
Don't touch any other files or refactor anything unrelated to this fix.
```

Keep fixes scoped to one issue per prompt — same token-saving reasoning as the build phases. A "fix everything you found" prompt forces the agent to touch many files at once, which is expensive and harder for you to verify afterward.

---

## A note on why this order matters

Steps 1–3 are cheap (mostly reading/summarizing). Steps 4–8 target the specific risk areas for this app: silent bad data, wrong storage, chatbot hallucination, broken Tithi-based recurrence, and leaked secrets. Step 9 is for *you* — it's the fastest way to build real understanding of code you didn't write, without needing to read it yourself line by line. Only fix things (Step 10) once you know exactly what's wrong and where.
