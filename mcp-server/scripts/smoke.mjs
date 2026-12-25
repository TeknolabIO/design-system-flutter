import { spawn } from "node:child_process";
import { setTimeout as delay } from "node:timers/promises";

const port = Number(process.env.SMOKE_PORT ?? 8799);
const token = "smoke-test-token";
const base = "http://127.0.0.1:" + port;

const child = spawn(process.execPath, ["dist/index.js"], {
  env: { ...process.env, MCP_STANDALONE: "1", PORT: String(port), MCP_BEARER_TOKEN: token },
  stdio: ["ignore", "pipe", "pipe"],
});

let output = "";
child.stdout.on("data", (chunk) => { output += chunk.toString(); });
child.stderr.on("data", (chunk) => { output += chunk.toString(); });

async function waitForHealth() {
  for (let i = 0; i < 40; i++) {
    try {
      const res = await fetch(base + "/health");
      if (res.ok) return res;
    } catch {}
    await delay(150);
  }
  throw new Error("health check did not start\n" + output);
}

async function rpc(body, auth) {
  const headers = { "content-type": "application/json", accept: "application/json" };
  if (auth) headers.authorization = auth;
  const res = await fetch(base + "/", { method: "POST", headers, body: JSON.stringify(body) });
  const text = await res.text();
  return { status: res.status, json: text ? JSON.parse(text) : null };
}

try {
  const health = await waitForHealth();
  const healthJson = await health.json();
  if (health.status !== 200 || healthJson.ok !== true) throw new Error("health failed");

  const missing = await rpc({ jsonrpc: "2.0", id: 1, method: "initialize", params: {} });
  if (missing.status !== 401) throw new Error("expected 401 without token, got " + missing.status);

  const bad = await rpc({ jsonrpc: "2.0", id: 1, method: "initialize", params: {} }, "Bearer wrong-token");
  if (bad.status !== 401) throw new Error("expected 401 with invalid token, got " + bad.status);

  const auth = "Bearer " + token;
  const init = await rpc({
    jsonrpc: "2.0",
    id: 1,
    method: "initialize",
    params: { protocolVersion: "2025-03-26", capabilities: {}, clientInfo: { name: "smoke", version: "0.0.0" } },
  }, auth);
  if (init.status !== 200 || !init.json?.result?.serverInfo?.name) {
    throw new Error("initialize failed: " + JSON.stringify(init));
  }

  const listed = await rpc({ jsonrpc: "2.0", id: 2, method: "tools/list", params: {} }, auth);
  const names = (listed.json?.result?.tools ?? []).map((tool) => tool.name);
  for (const required of ["list_packages", "get_agents_md", "list_skills", "read_skill", "get_package_docs", "get_starter_code", "generate_brand_tokens"]) {
    if (!names.includes(required)) throw new Error("missing tool " + required);
  }

  const called = await rpc({
    jsonrpc: "2.0",
    id: 3,
    method: "tools/call",
    params: { name: "generate_brand_tokens", arguments: { brandName: "Acme", primary: "#112233", secondary: "#445566" } },
  }, auth);
  const text = called.json?.result?.content?.[0]?.text ?? "";
  if (called.status !== 200 || !text.includes("Acme") || !text.includes("#112233")) {
    throw new Error("tools/call failed: " + JSON.stringify(called));
  }

  const agents = await rpc({
    jsonrpc: "2.0",
    id: 4,
    method: "tools/call",
    params: { name: "get_agents_md", arguments: {} },
  }, auth);
  const agentsText = agents.json?.result?.content?.[0]?.text ?? "";
  if (!agentsText.includes("MCP_BEARER_TOKEN")) throw new Error("AGENTS.md was not served");

  console.log(JSON.stringify({
    ok: true,
    service: healthJson.service,
    health: health.status,
    unauthorizedMissing: missing.status,
    unauthorizedInvalid: bad.status,
    initialize: init.json.result.serverInfo.name,
    tools: names,
    generateBrandTokens: true,
    agentsMd: true,
  }, null, 2));
} finally {
  child.kill("SIGTERM");
}
