<div align="center">

<p align="center">
  <img src="assets/logo.svg" alt="Google AI Overview for OpenCode" width="160">
</p>

# 🧠 Google AI Overview for OpenCode

**Quota-free, API-key-free Google AI Overview — as a first-class provider inside OpenCode.**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![OpenCode](https://img.shields.io/badge/OpenCode-V2-000000.svg)](https://opencode.ai)
[![Node](https://img.shields.io/badge/Node-18%2B-339933.svg)](https://nodejs.org)
[![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB.svg)](https://python.org)

</div>

---

## ✨ What It Does

This project lets you use [Google AI Overview](https://support.google.com/websearch/answer/14170104) as a **real model in OpenCode's AI service provider list**:

- 🔍 Runs a Google search and returns the **AI Overview summary** with its citations
- 💸 **Free** — no API key, quota, or subscription required
- 🔌 **OpenAI-compatible adapter** makes it appear in OpenCode's model picker
- 🧹 Optional **cleanup filter** (removes Google's UI noise: "Copy", "Share", "Good/Bad response", `[Highlight ...]` markers)

```
OpenCode (model picker)
   └─ "Google AI Scraper" provider
        └─ OpenAI-compatible adapter (Node, localhost:15600)
             └─ Google AI Overview scraper backend (localhost:15551)
                  └─ Chrome extension → google.com → AI Overview
```

---

## 🚀 Installation

### Prerequisites

| Tool | Version | Notes |
|------|---------|-------|
| [Node.js](https://nodejs.org) | 18+ | Runs the adapter |
| [uv](https://docs.astral.sh/uv/) | 0.4+ | Runs the MCP backend |
| [Chrome](https://google.com/chrome) | — | Runs the extension |
| [OpenCode](https://opencode.ai) | V2 | Target application |

### Step 1 — Install the browser extension

Install the **"Google AI Overview Scraper"** extension from the Chrome Web Store:

👉 https://chromewebstore.google.com/detail/google-ai-overview-scrape/oidaeopefkgfpeigcjapebhppnbcocpc

In the extension settings, set the **server URL** to `http://localhost:15551`.

> 💡 **Zero dependencies:** The adapter is built entirely on Node.js built-in modules (`node:http`, `node:url`). `npm install` is **not required** — `node server.js` is all you need. npm is optional and only for advanced use.

### Step 2 — Install this repository

**Windows:**
```bash
install.bat
```

**macOS / Linux:**
```bash
chmod +x install.sh && ./install.sh
```

The script:
1. Checks that Node and uv are installed
2. Starts the adapter in the background (`localhost:15600`)

### Step 3 — OpenCode configuration

Add the following block to your `opencode.json` (usually `~/.config/opencode/opencode.json`) — full template in [opencode-config.example.json](opencode-config.example.json):

```json
{
  "providers": {
    "google-ai-scraper": {
      "name": "Google AI Scraper",
      "env": ["GOOGLE_AI_SCRAPER_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "http://127.0.0.1:15600/v1" },
      "models": {
        "google-ai-overview": {
          "modelID": "google-ai-overview",
          "name": "Google AI Overview",
          "variants": [
            { "id": "clean (default)", "settings": { "googleAiClean": true } },
            { "id": "raw", "settings": { "googleAiClean": false } }
          ]
        }
      }
    }
  }
}
```

> **Note:** The `GOOGLE_AI_SCRAPER_KEY` environment variable can hold any value (e.g. `local`). The adapter does not validate keys; this is just a placeholder required by OpenCode's provider schema.

### Step 4 — Use it! 🎉

1. Open the model picker in OpenCode (**Ctrl+P** or `/models`)
2. Find the **"Google AI Scraper"** provider
3. Select the **"Google AI Overview"** model
4. Ask your questions — get Google's AI Overview summary with citations!

---

## 🧹 Variants

| Variant | Behavior |
|---------|----------|
| **clean (default)** | Strips Google's UI noise ("Copy", "Share", "Good/Bad response", `[Highlight ...]` markers) |
| **raw** | Returns the raw output exactly as Google provides it |

---

## 🔧 MCP Server (optional)

You can also register the same scraper as an **MCP server**, so your agent can call `search`, `follow_up`, and `health` tools directly:

```json
{
  "mcp": {
    "servers": {
      "google-ai-scraper": {
        "type": "local",
        "command": ["uvx", "google-ai-scraper"],
        "enabled": true
      }
    }
  }
}
```

---

## 📁 Project Structure

```
google-ai-scraper-opencode/
├── adapter/
│   ├── server.js          # OpenAI-compatible adapter (Node)
│   └── package.json
├── assets/
│   └── logo.svg           # Project logo
├── opencode-config.example.json
├── install.sh             # macOS / Linux installer
├── install.bat            # Windows installer
├── LICENSE
└── README.md
```

---

## ⚠️ Important Notes

- This model is **not a real LLM**. It cannot code, call tools, or hold long conversations; it only returns Google search summaries.
- The **browser extension must be running**; otherwise requests time out.
- Each question triggers a new Google search; no conversation context is kept (except MCP `follow_up`).
- Usage is subject to Google's terms of service; excessive automated queries may be rate-limited.

---

## 📋 To Do

Planned work, tracked as checkboxes so they double as a roadmap:

### Adapter
- [ ] **Multi-language UI-noise cleanup** — extend the cleanup filter to French, German, Spanish and other Google UI locales (currently Turkish + English)
- [ ] **Follow-up / thread support** — reuse the backend's `follow_up` capability so consecutive questions in one chat share a Google thread
- [ ] **Configurable ports** — document and expose `GOOGLE_AI_ADAPTER_PORT` / `GOOGLE_AI_SCRAPER_URL` in the installer prompts
- [ ] **Auto-start service** — ship an optional Windows Task / macOS LaunchAgent so the adapter survives reboots without a startup-folder shortcut
- [ ] **Rate limiting & backoff** — add client-side throttling to stay well under Google's terms-of-service limits

### OpenCode integration
- [ ] **Install script** — merge the provider + MCP blocks into `opencode.json` automatically (with backup), instead of asking users to paste manually
- [ ] **Variant tooltips** — once OpenCode's model picker supports per-variant descriptions upstream, wire the variant `settings` to show them
- [ ] **Prebuilt release binaries** — publish a GitHub Actions workflow that builds a one-click installer for Windows / macOS / Linux

### Docs & DX
- [ ] **Screenshots** — add real usage screenshots (model picker, sample Q&A) to the README
- [ ] **FAQ section** — cover CAPTCHAs, logged-out Google, region availability, and extension health checks
- [ ] **Video demo** — short walkthrough of install → config → first query
- [ ] **Contributing guide** — `CONTRIBUTING.md` with dev setup and test instructions

---

## 📜 Version History

### v1.0.3 — `a68e886` (2026-12-13)
**style:** redesign logo to resemble Chrome browser icon

### v1.0.2 — `9e5dc48` (2026-12-13)
**style:** redesign logo with Google-style happy face and AI sparkle

### v1.0.1 — `c601205` (2026-12-13)
**docs:** add To Do roadmap to README

### v1.0.0 — `dab1034` (2026-12-13)
**docs:** add logo to README header

### v1.0.0 — `557942a` (2026-12-13)
**feat:** Google AI Overview provider for OpenCode

- OpenAI-compatible adapter (`adapter/server.js`) — zero dependencies, streaming + cleanup filter
- Provider & MCP configuration template (`opencode-config.example.json`)
- Windows (`install.bat`) and macOS/Linux (`install.sh`) installers
- MIT license, logo, and full README

---

## 📜 License

MIT — see [LICENSE](LICENSE) for details.