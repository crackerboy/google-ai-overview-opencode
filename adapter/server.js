
import http from "node:http";
import { URL } from "node:url";

// Google AI Overview Scraper backend (shared FastAPI backend)
const BACKEND = process.env.GOOGLE_AI_SCRAPER_URL || "http://127.0.0.1:15551";
const PORT = parseInt(process.env.GOOGLE_AI_ADAPTER_PORT || "15600", 10);

function sendJson(res, code, obj) {
  const body = JSON.stringify(obj);
  res.writeHead(code, { "Content-Type": "application/json" });
  res.end(body);
}

function sendText(res, code, text) {
  res.writeHead(code, { "Content-Type": "text/plain; charset=utf-8" });
  res.end(text);
}

// Extract the last user message
function lastUserText(body) {
  const messages = Array.isArray(body?.messages) ? body.messages : [];
  let text = "";
  for (let i = messages.length - 1; i >= 0; i--) {
    const m = messages[i];
    if (m?.role === "user") {
      if (typeof m.content === "string") text = m.content;
      else if (Array.isArray(m.content)) {
        text = m.content
          .filter((c) => c?.type === "text" && typeof c.text === "string")
          .map((c) => c.text)
          .join("\n");
      }
      if (text.trim()) break;
    }
  }
  return text.trim();
}

// Forward the request to the Google AI Scraper backend
async function askGoogle(query, timeoutMs = 120000) {
  const url = BACKEND + "/ask?q=" + encodeURIComponent(query) + "&mode=fast";
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const resp = await fetch(url, { signal: controller.signal });
    if (!resp.ok) {
      const err = await resp.text().catch(() => "");
      return { ok: false, error: "Backend error: HTTP " + resp.status + (err ? " " + err.slice(0, 300) : "") };
    }
    const data = await resp.json();
    if (data.error) return { ok: false, error: String(data.error) };
    return { ok: true, markdown: data.markdown || "", citations: data.citations || [], thread_id: data.thread_id };
  } catch (e) {
    if (e.name === "AbortError") return { ok: false, error: "Backend timed out (extension did not respond). Is Chrome open and is the extension installed?" };
    return { ok: false, error: "Backend connection error: " + e.message };
  } finally {
    clearTimeout(timer);
  }
}



// Strip Google AI Overview UI noise
function cleanOverview(markdown) {
  if (!markdown) return markdown;
  let t = markdown;

  // UI strings (copy/share/feedback)
  const uiPhrases = [
    "Panoya kopyalandıPanoya kopyalanamadı. Daha sonra tekrar deneyin.",
    "KopyalandıKopyalanamadıKopyala",
    "KopyalandıKopyalanamadı",
    "Panoya kopyalandı",
    "Panoya kopyalanamadı",
    "Daha sonra tekrar deneyin.",
    "İyi yanıt",
    "Kötü yanıt",
    "Paylaş",
    "Kopyala",
    "İyi yanıtKötü yanıt",
    "Copied to clipboardCopied to clipboard failed. Please try again later.",
    "CopiedCopied to clipboard failed to copy",
    "CopiedCopied failed to copy",
    "Copied",
    "Copy",
    "Share",
    "Good response",
    "Bad response",
    "Good responseBad response",
    "Highlight start",
    "Highlight end",
  ];
  for (const p of uiPhrases) {
    // remove every occurrence
    while (t.includes(p)) t = t.replace(p, "");
  }

  // Google highlight markers: strip backslashes before [ or ], then remove the markers
  t = t.replace(/\\+(?=[\[\]])/g, "");
  t = t.replace(/\[Vurgu başlangıcı\]/g, "").replace(/\[Vurgu sonu\]/g, "");
  t = t.replace(/\[Highlight start\]/g, "").replace(/\[Highlight end\]/g, "");
  // Whitespace cleanup after marker removal
  t = t.replace(/\s{2,}/g, " ").replace(/ \. /g, ". ");

  // Collapse blank lines and trim
  t = t.replace(/\n{3,}/g, "\n\n").trim();

  return t;
}

// Send an OpenAI SSE chunk
function sendSse(res, obj) {
  res.write("data: " + JSON.stringify(obj) + "\n\n");
}

// Build a streaming response
async function streamChat(res, body, content) {
  const model = body.model || "google-ai-overview";
  const id = "chatcmpl-google-ai-" + Date.now();
  const created = Math.floor(Date.now() / 1000);
  res.writeHead(200, {
    "Content-Type": "text/event-stream",
    "Cache-Control": "no-cache",
    Connection: "keep-alive",
  });
  // role chunk
  sendSse(res, { id, object: "chat.completion.chunk", created, model, choices: [{ index: 0, delta: { role: "assistant" }, finish_reason: null }] });
  // content chunks (line-based)
  const lines = content.split("\n");
  for (const line of lines) {
    sendSse(res, { id, object: "chat.completion.chunk", created, model, choices: [{ index: 0, delta: { content: line + "\n" }, finish_reason: null }] });
  }
  // done
  sendSse(res, { id, object: "chat.completion.chunk", created, model, choices: [{ index: 0, delta: {}, finish_reason: "stop" }] });
  res.write("data: [DONE]\n\n");
  res.end();
}

const server = http.createServer(async (req, res) => {
  const parsed = new URL(req.url, "http://127.0.0.1:" + PORT);
  const path = parsed.pathname;

  if (req.method === "GET" && (path === "/v1/models" || path === "/models")) {
    return sendJson(res, 200, {
      object: "list",
      data: [
        {
          id: "google-ai-overview",
          object: "model",
          created: 0,
          owned_by: "google-ai-scraper",
        },
      ],
    });
  }

  if (req.method === "GET" && (path === "/health" || path === "/")) {
    let backendOk = false;
    let extStatus = "unknown";
    try {
      const h = await fetch(BACKEND + "/health", { signal: AbortSignal.timeout(1500) });
      if (h.ok) {
        const j = await h.json();
        backendOk = true;
        extStatus = j.extension_status || j.status;
      }
    } catch {}
    return sendJson(res, 200, {
      status: "ok",
      backend: BACKEND,
      backendOk,
      extensionStatus: extStatus,
      note: "OpenAI-compatible adapter. Model: google-ai-overview. Variants: clean (default), raw.",
    });
  }

  if (req.method === "POST" && path === "/v1/chat/completions") {
    let body = {};
    try {
      body = JSON.parse(await readBody(req));
    } catch {
      return sendJson(res, 400, { error: { message: "Invalid JSON", type: "invalid_request_error" } });
    }

    const query = lastUserText(body);
    if (!query) {
      return sendJson(res, 400, { error: { message: "No user message found", type: "invalid_request_error" } });
    }

    const result = await askGoogle(query);
    if (!result.ok) {
      return sendJson(res, 502, {
        error: { message: result.error, type: "upstream_error" },
      });
    }

    // Variant detection: body.variant, body.googleAiClean, model string #raw/#ham
    const modelStr = String(body.model || "google-ai-overview");
    const variant = body.variant || (modelStr.includes("#raw") || modelStr.includes("#ham") ? "raw" : "default");
    const rawRequested = variant === "raw" || variant === "ham" || body.googleAiClean === false;
    const clean = !rawRequested;
    const rawMd = result.markdown || "";
    const md = clean ? cleanOverview(rawMd) : rawMd;
    const content = md
      ? md + (result.citations?.length ? "\n\n**Kaynaklar:**\n" + result.citations.map((c) => "- " + c).join("\n") : "")
      : "Google AI Overview not found.";

    if (body.stream) {
      return streamChat(res, body, content);
    }

    return sendJson(res, 200, {
      id: "chatcmpl-google-ai-" + Date.now(),
      object: "chat.completion",
      created: Math.floor(Date.now() / 1000),
      model: body.model || "google-ai-overview",
      choices: [
        {
          index: 0,
          message: { role: "assistant", content },
          finish_reason: "stop",
        },
      ],
      usage: { prompt_tokens: query.length, completion_tokens: content.length, total_tokens: query.length + content.length },
    });
  }

  sendJson(res, 404, { error: { message: "Not found: " + req.method + " " + path, type: "not_found" } });
});

function readBody(req) {
  return new Promise((resolve, reject) => {
    let data = "";
    req.on("data", (c) => (data += c));
    req.on("end", () => resolve(data));
    req.on("error", reject);
  });
}

server.listen(PORT, "127.0.0.1", () => {
  console.log("[google-ai-scraper-adapter] OpenAI-compatible adapter running: http://127.0.0.1:" + PORT + "/v1");
  console.log("[google-ai-scraper-adapter] Backend: " + BACKEND);
});
