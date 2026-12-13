<div align="center">

# 🧠 Google AI Overview for OpenCode

**Quota-free, API-key-free Google AI Overview — as a first-class provider inside OpenCode.**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![OpenCode](https://img.shields.io/badge/OpenCode-V2-000000.svg)](https://opencode.ai)
[![Node](https://img.shields.io/badge/Node-18%2B-339933.svg)](https://nodejs.org)
[![Chrome](https://img.shields.io/badge/Chrome-Google-4285F4.svg)](https://google.com/chrome)

</div>

---

## ✨ What It Does

This project turns [Google AI Overview](https://support.google.com/websearch/answer/14170104) into a **real model in OpenCode's AI service provider list** — and it works **even when your regular Chrome is closed**.

- 🔍 Runs a real Google search and returns the **AI Overview summary** with its citations
- 💸 **Free** — no API key, quota, or subscription required
- 🕵️ **Hidden background Chrome** — a dedicated Chrome instance loads the scraper extension off-screen, so you never have to open a browser
- 🔌 **OpenAI-compatible adapter** makes it appear in OpenCode's model picker
- 🧹 Optional **cleanup filter** (strips Google's UI noise: "Copy", "Share", "Good/Bad response", `[Highlight ...]` markers)

```
OpenCode (model picker)
   └─ "Google AI Scraper" provider
        └─ OpenAI-compatible adapter (Node, localhost:15600)
             └─ Google AI Overview scraper backend (localhost:15551)
                  └─ Hidden background Chrome + extension (off-screen, port 9223)
                       └─ google.com → AI Overview
```

> 💡 **Why hidden Chrome and not headless?** Google detects headless browsers and blocks them with a CAPTCHA / "unusual traffic" page. A *normal* Chrome window moved off-screen is not detected, so the extension can scrape AI Overview reliably.

---

## 🚀 Installation

### Prerequisites

| Tool | Version | Notes |
|------|---------|-------|
| [Node.js](https://nodejs.org) | 18+ | Runs the adapter |
| [uv](https://docs.astral.sh/uv/) | 0.4+ | Runs the MCP backend & hidden Chrome |
| [Google Chrome](https://google.com/chrome) | Current | Hosts the scraper extension |
| [OpenCode](https://opencode.ai) | V2 | Target application |

### Step 1 — Install the browser extension

Install the **"Google AI Overview Scraper"** extension from the Chrome Web Store, in your **regular** Chrome:

👉 https://chromewebstore.google.com/detail/google-ai-overview-scrape/oidaeopefkgfpeigcjapebhppnbcocpc

In the extension settings, set the **server URL** to `http://localhost:15551`. Keep the extension **enabled** — the installer copies it from your profile for the hidden Chrome.

> 💡 **Zero dependencies:** the adapter runs on Node.js built-ins only (`node:http`, `node:url`). No `npm install` needed.

### Step 2 — Install this repository

**Windows:**
```bat
install.bat
```

**macOS / Linux:**
```bash
chmod +x install.sh && ./install.sh
```

The install script:
1. Verifies Node, uv and Chrome
2. Copies the extension from your Chrome profile into `~/.config/opencode/extensions/`
3. Starts the **hidden background Chrome**, the **backend**, and the **adapter**
4. Prints the `opencode.json` block to paste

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

> **Note:** `GOOGLE_AI_SCRAPER_KEY` can hold any value (e.g. `local`). The adapter does not validate keys; it only satisfies OpenCode's provider schema.

### Step 4 — Use it! 🎉

1. Open the model picker in OpenCode (**Ctrl+P** or `/models`)
2. Find the **"Google AI Scraper"** provider
3. Select the **"Google AI Overview"** model
4. Ask away — Google's AI Overview with citations, **no need to open Chrome**

---

## 🕵️ How the hidden Chrome works

`start-all.bat` / `start-all.sh` runs three services:

| Service | Port | Role |
|---------|------|------|
| Hidden Chrome | 9223 (debug) | Loads the extension off-screen (`--window-position=-10000,-10000`), same profile reused |
| Backend (`google-ai-scraper`) | 15551 | FastAPI + browser-extension relay |
| Adapter (`server.js`) | 15600 | Translates OpenAI-compatible requests to the backend |

It is **idempotent**: each component is only started if its port is not already listening, so you can run it any time without duplicates.

**Auto-start on login (Windows):** the installer places `google-ai-overview-start.bat` in your Startup folder. Everything comes up by itself after reboot — Chrome stays hidden.

---

## 🧹 Variants

| Variant | Behavior |
|---------|----------|
| **clean (default)** | Strips Google's UI noise ("Copy", "Share", "Good/Bad response", `[Highlight ...]` markers) |
| **raw** | Returns the raw output exactly as Google provides it |

---

## 🔧 MCP Server (optional)

You can also register the scraper backend as an **MCP server**, so your agent can call `search`, `follow_up`, and `health` directly:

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
│   └── server.js          # OpenAI-compatible adapter (Node, zero deps)
├── assets/
│   └── logo.svg           # Project logo
├── opencode-config.example.json
├── setup-extension.bat    # Copies the extension from Chrome profile
├── start-all.bat          # Starts hidden Chrome + backend + adapter
├── start-all.sh           # (same for macOS / Linux)
├── install.bat            # Windows installer (calls setup + start)
├── install.sh             # macOS / Linux installer
├── LICENSE
└── README.md
```

---

## ⚠️ Important Notes

- This model is **not a real LLM** — it cannot code, call tools, or hold long conversations; it returns Google search summaries.
- The **hidden Chrome must be running** for requests to work — `start-all.bat` handles this automatically at login.
- Each question triggers a fresh Google search; no conversation context is kept (except MCP `follow_up`).
- Usage is subject to Google's terms of service; excessive automated queries may be rate-limited.
- On very first run, Google may show a CAPTCHA to the hidden browser; opening the hidden Chrome profile once (or waiting) usually resolves it.

---

## 📋 To Do

Planned work, tracked as checkboxes so they double as a roadmap:

### Adapter
- [ ] **Multi-language UI-noise cleanup** — extend the cleanup filter to French, German, Spanish and other Google UI locales (currently Turkish + English)
- [ ] **Follow-up / thread support** — reuse the backend's `follow_up` capability so consecutive questions in one chat share a Google thread
- [ ] **Configurable ports** — document and expose `GOOGLE_AI_ADAPTER_PORT` / `GOOGLE_AI_SCRAPER_URL`
- [ ] **start-all.sh (macOS/Linux)** — port the launcher beyond Windows
- [ ] **CAPTCHA resilience** — automatic retry + cookie warming for the hidden Chrome profile

### OpenCode integration
- [ ] **Install script** — merge the provider + MCP blocks into `opencode.json` automatically (with backup)
- [ ] **Variant tooltips** — once OpenCode's model picker supports per-variant descriptions upstream
- [ ] **Prebuilt release binaries** — GitHub Actions one-click installer

### Docs & DX
- [ ] **Screenshots** — real usage screenshots in the README
- [ ] **FAQ section** — CAPTCHAs, Google restrictions, extension health checks
- [ ] **Contributing guide** — `CONTRIBUTING.md`

---

## 📜 Version History

### v1.1.0 — Hidden Chrome architecture
- **feat:** background hidden Chrome instead of a visible browser window
- **feat:** `setup-extension.bat` copies the extension from the Chrome profile
- **feat:** `start-all.bat` idempotent launcher (hidden Chrome + backend + adapter)
- **fix:** works while your regular Chrome is closed

### v1.0.3 — `a68e886`
**style:** redesign logo to resemble Chrome browser icon

### v1.0.0 — `557942a`
**feat:** initial release — provider, adapter, installers, MIT license

---

## 📜 License

MIT — see [LICENSE](LICENSE) for details.