# Gujarati Panchang Calendar — UI/UX Design Specification

## 1. Design Concept & Rationale

The core idea: the app should feel like flipping through a physical **Panchang diary/almanac** — the kind printed on thick ivory paper with maroon ink and gold-stamped borders that Gujarati households keep on a shelf. Moving forward a month feels like turning a diary page upward and off the top of the "desk"; moving back feels like pulling a page back down from above. This single signature motion is the one moment of visual boldness in the app — everything else stays quiet, legible, and calm so the dense daily data (Tithi, Choghadiya, timings) stays easy to read.

This grounding matters because a panchang app lives or dies on **trust and legibility**, not decoration. The design should read as a well-made reference object, not a flashy consumer app.

---

## 2. Design Tokens

### Color palette
| Token | Hex | Role |
|---|---|---|
| Parchment Ivory | `#F6EFE2` | Primary background — the "page" |
| Deep Maroon | `#7A1F2B` | Primary brand color — headers, primary buttons, cover-style accents |
| Marigold Saffron | `#E08E1D` | Festival highlights, active states, today-marker |
| Antique Gold | `#B8862E` | Borders, dividers, foil-stamp accents, page-edge lines |
| Indigo Night | `#232B4D` | Night Choghadiya table, dark mode base, moon/night iconography |
| Charcoal Ink | `#2B2420` | Body text — reads like ink on paper, never pure black |

Dark mode: invert to Indigo Night background with Parchment Ivory text and Marigold Saffron accents retained — keeps the "ink on a surface" feeling rather than a generic black UI.

### Making colors truly global (single source of truth)
The table above defines **named tokens**, not just colors to eyeball-match. For a color change to actually propagate everywhere automatically, every component must reference the *token name*, never a raw hex value directly in its own code. Concretely, per platform:

- **Web (React/Next.js)**: define all tokens as CSS custom properties on `:root` (e.g. `--color-maroon: #7A1F2B;`) or as a Tailwind theme config. Every component uses `var(--color-maroon)` or the Tailwind class (`bg-maroon`) — never a literal `#7A1F2B` inline anywhere else.
- **Android (Kotlin)**: define tokens once in `colors.xml` or a `Color.kt` object (e.g. `val Maroon = Color(0xFF7A1F2B)`) and reference that constant from every Composable/View — never hardcode the hex in a layout file.
- **Flutter**: define a single `AppColors` class or a custom `ThemeData.colorScheme`, and reference `AppColors.maroon` / `Theme.of(context).colorScheme...` throughout — never a literal `Color(0xFF7A1F2B)` inside individual widgets.

The rule that keeps this honest during development: **if you ever type a raw hex code inside a screen/component file, stop — it should be pulling from the token file instead.** This is what makes "change Deep Maroon once, it updates everywhere" actually true, rather than something you have to manually hunt down and fix in 15 places.

### Typography
- **Display / headers** (month names, screen titles, festival names): a warm serif with slight stamped-letterpress character — e.g. **Fraunces** (bold/semibold). Used for Month + Year on the calendar, section titles, festival names.
- **Body / data** (Panchang values, Choghadiya times, list text): a clean, highly legible grotesque sans — e.g. **Inter** or **Work Sans**. Numbers and times must never be in the display serif — legibility of digits matters more than personality here.
- **Gujarati script support**: pair both roles with **Noto Sans Gujarati** for Gujarati text, matched at the same weight/size scale as the Latin pairing so mixed Gujarati/English lines (very common in this app — "આજની Tithi") sit evenly.
- Type scale: Display 28/22/18, Body 16/14/12 (px, desktop; scale down 1 step on mobile via the responsive rules in Section 6). Line length for body text kept under 80 characters.

### Layout principles
- Content is **left-aligned**, not centered — this is a data/reference tool, not a marketing page. Centered alignment is reserved only for the empty-state illustrations and the splash/loading moment.
- Generous margin framing every screen, like a printed page border — echoes the "page" metaphor without literally drawing a border on every card (avoid the SaaS-card-with-shadow-on-everything look).
- Corner radius: **sharp/minimal** (2–4px) on data tables and cards — evokes printed paper, not app-chrome. Reserve a slightly larger radius (8px) only for floating/interactive elements (FAB, bottom sheet) so the interface still visually distinguishes "paper" from "controls."

---

## 3. Signature Interaction: The Diary Page-Flip Month Navigation

This is the one moment of real motion in the app — everything else stays restrained.

### How it works
- **Swipe/scroll up** (or tap the "forward" chevron) → the current month's page lifts from the bottom edge and rotates/slides upward and away, like a diary page being turned over the top, revealing the next month's page underneath, which settles into place.
- **Swipe/scroll down** (or tap the "back" chevron) → the reverse: the current page drops down and off the bottom, and the previous month's page slides down from the top, as if pulling a page back down.
- A **thin gold page-edge line** (Antique Gold) at the top and bottom of the calendar card during the transition sells the "stacked diary pages" illusion without needing a literal 3D page-curl effect (which is expensive to render well and risks looking gimmicky — a flat slide+slight-scale+shadow gives 90% of the feeling at a fraction of the complexity/perf cost).
- Transition duration: ~280–320ms, eased (ease-in-out), so it reads as deliberate and physical, not sluggish.
- **Reduced-motion setting**: replace the slide with a simple 150ms cross-fade — same content change, no motion, respecting accessibility preferences.

### Input mapping by device
| Device | Forward | Backward |
|---|---|---|
| Mobile (touch) | Swipe up on the calendar card | Swipe down on the calendar card |
| Tablet (touch) | Swipe up/down, or tap chevron buttons flanking the month title | Same |
| Desktop (mouse/trackpad) | Click the "▲ Next month" chevron, or scroll-wheel up over the calendar | Click "▼ Previous month" chevron, or scroll-wheel down |
| Desktop (keyboard) | `↑` arrow or `Page Up` when calendar is focused | `↓` arrow or `Page Down` |

Always show the forward/backward chevrons as a visible fallback control even on touch devices — never rely on swipe-only discoverability.

---

## 4. Screen-by-Screen Breakdown

### 4.1 Home
- Header: today's Gregorian date + Vikram Samvat date + weekday, in Display type
- **Today's Panchang summary card**: Tithi, Nakshatra, current Choghadiya slot (highlighted if Shubh/Amrut, muted styling if Kaal/Rog), sunrise/sunset — the single most-viewed piece of content, so it sits above the fold with no scrolling required
- Horizontal scroll strip: "Upcoming" — next 3–4 festivals/vrat days as small cards with date + name
- Quick-access row of icon buttons: Calendar / Choghadiya / Muhurat / Chatbot
- Floating Action Button (bottom-right, thumb-reachable): "+ Add Reminder"

### 4.2 Calendar (month view — the diary-page screen)
- Month + Year in Display type, centered above the grid, with forward/backward chevrons on either side
- 7-column date grid, each cell showing: Gregorian date number (large), Gujarati Tithi label (small, below), a colored dot for festival/vrat days (Marigold Saffron = festival, Antique Gold = vrat/ekadashi)
- Today's cell: Maroon filled circle behind the date number
- Tap a date → bottom sheet (mobile) or side panel (desktop/tablet) slides in with that day's full Panchang detail, rather than a full page navigation — keeps the calendar page itself intact so the user can keep flipping without losing context
- Small "Jump to today" text-button, appears only when viewing a month other than the current one

### 4.3 Day Detail (bottom sheet / side panel)
- Full Panchang table: Tithi, Vaar, Nakshatra, Yoga, Karana, sunrise/sunset, moonrise/moonset, Rahu Kaal/Yamaganda/Gulika Kaal, Abhijit Muhurat
- Day/Night Choghadiya as two small horizontal timeline strips (not a plain table) — each of the 7 slots shown as a proportionally-sized segment colored by quality (green-toned = Shubh/Amrut/Labh/Char, muted red-toned = Kaal/Rog/Udveg), with the current time indicated by a thin marker line if viewing today
- "Set reminder for this day" button at the bottom

### 4.4 Choghadiya (standalone tab)
- Same day/night timeline-strip component as the Day Detail sheet, but full-width and the primary content of the screen
- Date picker at top to check any date's Choghadiya, not just today's

### 4.5 Muhurat
- Filter chips row: Marriage / Griha Pravesh / Vehicle / Business / Naming / Travel / Engagement
- Results as a vertical list of date cards, each showing date, time window, and a "quality" tag
- Range selector (next 30/60/90 days) as a segmented control

### 4.6 Rashi
- Horizontal swipeable row of 12 zodiac icons at top to select a Rashi
- Below: Today's/Weekly/Monthly toggle (segmented control), then the horoscope text block
- Lucky color/number/day shown as small labeled chips, not paragraph text — quicker to scan

### 4.7 Festivals & Holidays
- Toggle at top: Hindu / Jain / Both
- Grouped list by month, sticky month-label headers as you scroll
- Each entry: date, name (Display type), one-line significance, small icon indicating type (festival/vrat/bank holiday)

### 4.8 My Reminders
- List of user-added reminders, grouped "Upcoming" / "This month" / "Later"
- Each item shows whether it recurs by solar date or by Tithi (small badge: "📅 Date" vs "🌙 Tithi") — this distinction is functionally important (Section 6 of the earlier feature spec) so it must be visible at a glance, not buried in settings
- Swipe-to-delete (mobile), hover-to-reveal delete icon (desktop)
- Empty state: "No reminders yet — add a birthday, anniversary, or vrat day to get notified" with the same "+ Add Reminder" action as the Home FAB

### 4.9 Chatbot ("Ask Panchang")
- Standard chat thread layout, message bubbles in Parchment Ivory (bot) and Maroon-tinted (user)
- Persistent input bar at bottom with a mic icon (voice input, v2) and send button
- Suggested-question chips above the input on first open: "આજની તિથિ?" / "Next Ekadashi?" / "Best muhurat this month?" — teaches users what it can answer
- When the bot answers a factual question (Tithi/Choghadiya/holiday), show the answer with a small "Source: today's Panchang" caption so users trust it's a real lookup, not a generated guess

### 4.10 Settings
- Grouped list style (standard iOS/Android settings pattern — no need to reinvent this screen): Language, Calendar system (Hindu/Jain), Location, Notification preferences, Theme, About

---

## 5. Component Library

| Component | Notes |
|---|---|
| **Primary button** | Maroon fill, Ivory text, 4px radius, used for one primary action per screen only |
| **Secondary button** | Ivory fill, Maroon 1px border + text, for secondary actions |
| **Icon button** | Used for chevrons, settings gear, chat mic — 44×44px minimum touch target |
| **Date cell** | Calendar grid unit — states: default, today, has-festival, has-vrat, selected |
| **Choghadiya segment** | Proportional timeline block, states: shubh, ashubh, current-time-marker |
| **Tag/chip** | Used for filters (Muhurat types, lucky color/number) and reminder recurrence badges |
| **Bottom sheet** (mobile/tablet) / **Side panel** (desktop) | Same component, responsive presentation — see Section 6 |
| **FAB** | Single instance app-wide, bottom-right, for "Add Reminder" |
| **Segmented control** | Used for Today/Weekly/Monthly and date-range filters |
| **Chat bubble** | Two variants (bot/user), plus a "source caption" sub-component for factual answers |

---

## 6. Responsive / Cross-Device Behavior

| Breakpoint | Navigation pattern | Calendar layout | Day detail |
|---|---|---|---|
| **Mobile** (< 600px) | Bottom tab bar: Home / Calendar / Muhurat / Chatbot / More | Full-width single month, page-flip via swipe | Bottom sheet, slides up over ~70% of screen height |
| **Tablet** (600–1024px) | Left icon-rail navigation (collapsed sidebar) | Full-width month, larger date cells, page-flip via swipe or chevrons | Side panel sliding in from the right, ~40% width |
| **Desktop/Web** (> 1024px) | Full left sidebar with labels | Month calendar occupies ~60% width; a persistent "Today's Panchang" summary card sits alongside it at all times (no need to navigate away to see today's data) | Side panel, ~35% width, or inline expansion of the clicked date cell |

- All touch targets ≥ 44×44px regardless of breakpoint.
- The page-flip transition mechanics (Section 3) stay identical across breakpoints — only the input method and the calendar's on-screen width change.
- Text and layout must support **Gujarati script line-height differences** (Gujarati glyphs run slightly taller than Latin) — build the type scale with extra line-height headroom rather than a Latin-only baseline.

---

## 7. Motion & Accessibility Principles

- One orchestrated motion moment (the page-flip) carries the app's personality; everything else (button presses, sheet open/close) uses simple, fast (≤150ms) fades/slides that just confirm the action happened — no decorative hover animations on every card.
- Visible keyboard focus outlines (Marigold Saffron, 2px) on all interactive elements for desktop/keyboard users.
- Color is never the only signal: festival/vrat days carry both a colored dot *and* a small icon; Choghadiya quality is shown with both color *and* label text, for colorblind accessibility.
- Respect `prefers-reduced-motion`: page-flip becomes a cross-fade, as noted in Section 3.
- Minimum contrast ratio 4.5:1 for all body text against its background in both light and dark themes.

---

## 8. Voice & Microcopy

- Plain, direct language, matching the earlier feature spec's tone — no marketing language.
- Empty states are invitations to act, not apologies: "No reminders yet — add one" rather than "Sorry, nothing here."
- Errors state what happened and what to do: "Couldn't load this month's Panchang. Check your connection and try again," not a generic "Something went wrong."
- Button labels are always the action itself: "Add Reminder," "Set Reminder," "Try Again" — never vague verbs like "Submit" or "OK."
