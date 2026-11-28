# Plugins & Tools List — Gujarati Panchang Calendar App

Organized by where you'll use each one: design, Android development, backend development, and testing/ops.

---

## 1. Figma Plugins (design phase)

| Plugin | What it's for |
|---|---|
| **Figma Variables** (built-in, not a plugin) | Set up your color/type tokens (Deep Maroon, Marigold Saffron, etc.) as real Figma variables — required for the MCP/Dev Mode pipeline to expose clean tokens to your coding agent, instead of flat hex values per shape |
| **Tokens Studio for Figma** | If you want tokens managed in a more structured way (JSON-based) that can also export directly to code (CSS variables / JSON theme files) — useful if you want the token file itself, not just Figma variables |
| **Figma to Code / Anima** (optional) | Alternative design-to-code plugins if you want a second opinion alongside the official Figma MCP server, though the MCP server (Section 3 of the build prompt file) is the primary recommended path |
| **Content Reel** or **Unsplash plugin** | Quick placeholder imagery while mocking up screens (festival icons, illustrations for empty states) |

---

## 2. Figma / Coding-Agent Integration (the pipeline itself)

| Tool | Purpose |
|---|---|
| **Figma Dev Mode** | Turn this on for the file — required before the MCP server can expose structured design data |
| **Figma MCP Server** (remote: `https://mcp.figma.com/mcp`) | Connects your Figma file to your coding agent (Claude Code, Cursor, VS Code+Copilot, Windsurf) — works on all Figma plans in the current beta |

---

## 3. Android Studio Plugins (mobile development)

| Plugin | What it's for |
|---|---|
| **Kotlin plugin** (bundled by default) | Core language support — already included |
| **Firebase / Google Services plugin** | Needed if you keep FCM for notification delivery (Section 13 of the feature spec) |
| **MongoDB for VS Code** (if editing backend from the same machine) | Browse/query your MongoDB collections directly from the editor instead of switching to Compass every time |
| **ADB Idea** | Faster app reinstall/clear-data during testing, saves repetitive manual ADB commands |
| **Rainbow Brackets** | Optional readability plugin for nested Compose UI code |
| **Detekt** | Kotlin static analysis/linting — catches style and correctness issues before you commit |

---

## 4. VS Code Extensions (backend / web development)

| Extension | What it's for |
|---|---|
| **Python** (Microsoft) | Core FastAPI backend development — linting, debugging, IntelliSense |
| **Pylance** | Faster/better Python type-checking, pairs with the Python extension |
| **MongoDB for VS Code** | Connect to your MongoDB Atlas cluster, browse collections, run queries without leaving the editor |
| **Thunder Client** or **REST Client** | Test your FastAPI endpoints (Panchang lookup, reminders CRUD) directly in the editor instead of switching to Postman |
| **GitLens** | See commit history/blame inline — useful once your coding agent is committing frequently across many small phases |
| **Docker** (if you containerize the backend) | Manage/build containers from inside VS Code |
| **ESLint** + **Prettier** (if building the React/Next.js web version) | Code quality/formatting for the web frontend |

---

## 5. API Testing & Debugging Tools

| Tool | What it's for |
|---|---|
| **Postman** or **Insomnia** | Test DivineAPI calls and your own FastAPI endpoints outside the app, before wiring up UI — catches data-shape issues early and cheaply |
| **MongoDB Compass** | Visual GUI for your MongoDB Atlas data — inspect reminders/panchang collections without writing queries |
| **ngrok** | Expose your local FastAPI backend to the internet temporarily, useful for testing the Android app against your backend before deploying it |

---

## 6. Browser Extensions (web version testing, later)

| Extension | What it's for |
|---|---|
| **React Developer Tools** | Debug the React/Next.js web version's component tree and state |
| **Lighthouse** (built into Chrome DevTools) | Check performance/accessibility scores for the web version against the accessibility bar set in Section 7 of the design spec |

---

## 8. Using OpenAI Codex Instead of Claude Code

If you use Codex CLI for any of the build phases instead of Claude Code, here's what changes and what doesn't:

**Works identically, no changes needed:**
- All Android Studio plugins (Section 3)
- All VS Code extensions (Section 4)
- All API testing/debugging tools (Section 5)
- All browser extensions (Section 6)
- These are editor/OS-level tools — completely independent of which AI agent you're using

**Needs different setup — Figma MCP server only:**
- Claude Code: one-line connect, `claude mcp add --transport http figma https://mcp.figma.com/mcp` (or install the official Figma plugin via `claude plugin install figma@claude-plugins-official`)
- Codex CLI: needs a bridging tool (`mcp-remote`) added to `~/.codex/config.toml`, since Codex's MCP support is STDIO-first and Figma's local Dev Mode server runs over HTTP:
```toml
network_access = true

[mcp_servers.figma]
command = "npx"
args = ["-y", "mcp-remote", "http://127.0.0.1:3845/mcp"]
```
- After saving this, run Codex and use the `/mcp` command to confirm the Figma server is connected before starting Phase 1 of the build plan.

## 9. Notes on installation order


You don't need all of these on day one. Rough order that matches the phased build plan:
1. **Figma + Dev Mode + MCP server** — before Phase 1 (design tokens)
2. **Android Studio + Kotlin + Firebase plugin** — before Phase 2 (Home screen)
3. **VS Code + Python + Pylance + MongoDB extension** — before Phase 5 (backend)
4. **Postman/Insomnia + MongoDB Compass** — alongside Phase 5, for testing the backend independently
5. Everything else (Detekt, GitLens, ngrok, browser dev tools) as you naturally hit the need for it — no benefit installing them before you're at that phase.
