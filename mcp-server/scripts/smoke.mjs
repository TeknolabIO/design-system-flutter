import { spawn } from "node:child_process";
import { setTimeout as delay } from "node:timers/promises";

const port = Number(process.env.SMOKE_PORT ?? 8799);
const token = "smoke-test-token";
const base = "http://127.0.0.1:" + port;
const endpoint = process.env.SMOKE_ENDPOINT ?? "";
const entry = process.env.SMOKE_ENTRY ?? "dist/index.js";

function start(extraEnv, p) {
  const child = spawn(process.execPath, [entry], {
    env: { ...process.env, MCP_STANDALONE: "1", PORT: String(p), MCP_BEARER_TOKEN: "", MCP_BEARER_TOKEN_SSM_PARAM: "", ...extraEnv },
    stdio: ["ignore", "pipe", "pipe"],
  });
  child.output = "";
  child.stdout.on("data", (chunk) => { child.output += chunk.toString(); });
  child.stderr.on("data", (chunk) => { child.output += chunk.toString(); });
  return child;
}

async function waitForHealth(child, p) {
  for (let i = 0; i < 60; i++) {
    try {
      const res = await fetch("http://127.0.0.1:" + p + "/health");
      if (res.ok) return res;
    } catch {}
    await delay(150);
  }
  throw new Error("health check did not start\n" + child.output);
}

async function rpc(body, auth, extraHeaders = {}, path = "/") {
  const headers = { "content-type": "application/json", accept: "application/json, text/event-stream", ...extraHeaders };
  if (auth) headers.authorization = auth;
  const res = await fetch(base + path, { method: "POST", headers, body: typeof body === "string" ? body : JSON.stringify(body) });
  const text = await res.text();
  let json = null;
  try { json = text ? JSON.parse(text) : null; } catch { json = text; }
  return { status: res.status, json, headers: res.headers };
}

function assert(cond, msg) {
  if (!cond) throw new Error(msg);
}

const results = {};
const child = start({ MCP_BEARER_TOKEN: token }, port);
const unconfiguredPort = port + 1;
const unconfigured = start({}, unconfiguredPort);
const ssmFailPort = port + 2;
const ssmFail = start({ MCP_BEARER_TOKEN_SSM_PARAM: "/nonexistent/smoke", AWS_ACCESS_KEY_ID: "smoke", AWS_SECRET_ACCESS_KEY: "smoke", AWS_REGION: "us-east-1", AWS_MAX_ATTEMPTS: "1", AWS_ENDPOINT_URL_SSM: "http://127.0.0.1:9" }, ssmFailPort);

try {
  const health = await waitForHealth(child, port);
  const healthJson = await health.json();
  assert(health.status === 200 && healthJson.ok === true, "health failed");
  assert(health.headers.get("cache-control") === "no-store", "missing cache-control");
  assert(health.headers.get("x-content-type-options") === "nosniff", "missing nosniff");
  results.health = health.status;

  if (endpoint) {
    const prefixed = await fetch(base + endpoint + "/health");
    assert(prefixed.status === 200, "prefixed health failed");
    results.prefixedHealth = prefixed.status;
  }

  const missing = await rpc({ jsonrpc: "2.0", id: 1, method: "initialize", params: {} });
  assert(missing.status === 401, "expected 401 without token, got " + missing.status);
  const expectedTitle = "TeknolabIO - Flutter Design System";
  const expectedChallenge = 'Bearer realm="' + expectedTitle + '"';
  assert(missing.headers.get("www-authenticate") === expectedChallenge, "unexpected WWW-Authenticate without token: " + missing.headers.get("www-authenticate"));
  results.wwwAuthenticate = expectedChallenge;
  const bad = await rpc({ jsonrpc: "2.0", id: 1, method: "initialize", params: {} }, "Bearer wrong-token");
  assert(bad.status === 401, "expected 401 with invalid token, got " + bad.status);
  assert(bad.headers.get("www-authenticate") === expectedChallenge, "unexpected WWW-Authenticate with invalid token: " + bad.headers.get("www-authenticate"));
  results.unauthorizedMissing = missing.status;
  results.unauthorizedInvalid = bad.status;

  await waitForHealth(unconfigured, unconfiguredPort);
  const noConfig = await fetch("http://127.0.0.1:" + unconfiguredPort + "/", { method: "POST", headers: { "content-type": "application/json", authorization: "Bearer anything" }, body: "{}" });
  assert(noConfig.status === 503, "expected 503 when unconfigured, got " + noConfig.status);
  results.unconfigured = noConfig.status;

  await waitForHealth(ssmFail, ssmFailPort);
  const ssmBroken = await fetch("http://127.0.0.1:" + ssmFailPort + "/", { method: "POST", headers: { "content-type": "application/json", authorization: "Bearer anything" }, body: "{}" });
  assert(ssmBroken.status === 503, "expected 503 when SSM lookup fails, got " + ssmBroken.status);
  results.ssmFailureFailClosed = ssmBroken.status;

  const auth = "Bearer " + token;
  const path = endpoint || "/";
  const init = await rpc({
    jsonrpc: "2.0",
    id: 1,
    method: "initialize",
    params: { protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "smoke", version: "0.0.0" } },
  }, auth, {}, path);
  assert(init.status === 200 && init.json?.result?.serverInfo?.name, "initialize failed: " + JSON.stringify(init.json));
  assert(init.json.result.protocolVersion === "2025-06-18", "protocol negotiation failed");
  assert(init.json.result.serverInfo.title === expectedTitle, "unexpected serverInfo.title: " + JSON.stringify(init.json.result.serverInfo));
  results.serverInfoTitle = init.json.result.serverInfo.title;
  const instructions = init.json.result.instructions ?? "";
  assert(typeof instructions === "string" && instructions.length > 0, "initialize missing instructions");
  assert(init.json.result.capabilities?.prompts && typeof init.json.result.capabilities.prompts === "object", "initialize missing capabilities.prompts");
  const expectedDefault = (healthJson.service ?? "").includes("astro") ? "ds-astro-three" : "ds_shadcn";
  assert(instructions.includes(expectedDefault), "instructions missing official default tier " + expectedDefault + ": " + instructions);
  results.initialize = init.json.result.protocolVersion;
  results.instructionsLength = instructions.length;
  results.instructionsDefaultTier = expectedDefault;

  const initOld = await rpc({ jsonrpc: "2.0", id: 1, method: "initialize", params: { protocolVersion: "1999-01-01" } }, auth);
  assert(initOld.json?.result?.protocolVersion === "2025-11-25", "unsupported version should negotiate latest");

  const badVersion = await rpc({ jsonrpc: "2.0", id: 2, method: "tools/list", params: {} }, auth, { "mcp-protocol-version": "1999-01-01" });
  assert(badVersion.status === 400, "expected 400 for bad MCP-Protocol-Version, got " + badVersion.status);
  results.badProtocolHeader = badVersion.status;

  const listed = await rpc({ jsonrpc: "2.0", id: 2, method: "tools/list", params: {} }, auth, { "mcp-protocol-version": "2025-06-18" }, path);
  const names = (listed.json?.result?.tools ?? []).map((tool) => tool.name);
  for (const required of ["list_packages", "get_agents_md", "list_skills", "read_skill", "get_package_docs", "get_starter_code", "generate_brand_tokens"]) {
    assert(names.includes(required), "missing tool " + required);
  }
  results.tools = names;
  const listedTools = listed.json?.result?.tools ?? [];
  assert(listedTools.length > 0, "tools/list returned no tools");
  for (const tool of listedTools) {
    const a = tool.annotations ?? {};
    assert(a.readOnlyHint === true && a.destructiveHint === false && a.idempotentHint === true && a.openWorldHint === false, "tool " + tool.name + " missing read-only annotations: " + JSON.stringify(a));
  }
  results.readOnlyAnnotations = listedTools.length;

  const called = await rpc({
    jsonrpc: "2.0",
    id: 3,
    method: "tools/call",
    params: { name: "generate_brand_tokens", arguments: { brandName: "Acme", primary: "#112233", secondary: "#445566" } },
  }, auth, {}, path);
  const text = called.json?.result?.content?.[0]?.text ?? "";
  assert(called.status === 200 && text.includes("Acme") && text.includes("#112233"), "tools/call failed: " + JSON.stringify(called.json));

  const agents = await rpc({ jsonrpc: "2.0", id: 4, method: "tools/call", params: { name: "get_agents_md", arguments: {} } }, auth);
  const agentsText = agents.json?.result?.content?.[0]?.text ?? "";
  assert(agentsText.includes("MCP_BEARER_TOKEN"), "AGENTS.md was not served");
  results.agentsMd = true;

  const skills = await rpc({ jsonrpc: "2.0", id: 5, method: "tools/call", params: { name: "list_skills", arguments: {} } }, auth);
  const skillNames = JSON.parse(skills.json?.result?.content?.[0]?.text ?? "[]");
  assert(skillNames.length >= 3, "skills missing from bundle");
  results.skills = skillNames;

  const promptsListed = await rpc({ jsonrpc: "2.0", id: 6, method: "prompts/list", params: {} }, auth, {}, path);
  const promptNames = (promptsListed.json?.result?.prompts ?? []).map((prompt) => prompt.name);
  assert(promptsListed.status === 200 && promptNames.includes("use-default-design-system"), "prompts/list failed: " + JSON.stringify(promptsListed.json));
  for (const skill of skillNames) {
    assert(promptNames.includes("skill-" + skill), "missing prompt for skill " + skill);
  }
  results.prompts = promptNames;

  const promptGot = await rpc({ jsonrpc: "2.0", id: 7, method: "prompts/get", params: { name: "use-default-design-system" } }, auth, {}, path);
  const promptMsg = promptGot.json?.result?.messages?.[0];
  assert(promptGot.status === 200 && promptMsg?.role === "user" && promptMsg?.content?.type === "text" && (promptMsg?.content?.text ?? "").includes(expectedDefault), "prompts/get use-default-design-system failed: " + JSON.stringify(promptGot.json));
  const skillPrompt = await rpc({ jsonrpc: "2.0", id: 8, method: "prompts/get", params: { name: "skill-" + skillNames[0] } }, auth, {}, path);
  const skillMsg = skillPrompt.json?.result?.messages?.[0];
  assert(skillPrompt.status === 200 && skillMsg?.role === "user" && skillMsg?.content?.type === "text" && (skillMsg?.content?.text ?? "").length > 0, "prompts/get skill prompt failed: " + JSON.stringify(skillPrompt.json));
  results.promptGet = true;

  const note = await rpc({ jsonrpc: "2.0", method: "notifications/initialized" }, auth);
  assert(note.status === 202, "expected 202 for notification, got " + note.status);
  results.notification = note.status;

  const batch = await rpc([{ jsonrpc: "2.0", id: 1, method: "ping" }], auth);
  assert(batch.status === 400, "expected 400 for batch, got " + batch.status);

  const big = await rpc(JSON.stringify({ jsonrpc: "2.0", id: 9, method: "ping", params: { pad: "x".repeat(300 * 1024) } }), auth);
  assert(big.status === 413, "expected 413 for oversized body, got " + big.status);
  results.oversized = big.status;

  const getMcp = await fetch(base + path, { headers: { authorization: auth } });
  assert(getMcp.status === 405, "expected 405 for GET on MCP path, got " + getMcp.status);

  console.log(JSON.stringify({ ok: true, entry, service: healthJson.service, ...results }, null, 2));
} finally {
  child.kill("SIGTERM");
  unconfigured.kill("SIGTERM");
  ssmFail.kill("SIGTERM");
}
