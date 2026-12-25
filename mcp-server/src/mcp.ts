import { createServer, type IncomingMessage, type ServerResponse } from "node:http";
import { timingSafeEqual } from "node:crypto";
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

export interface CatalogPackage {
  id: string;
  tier: string;
  line: string;
  path: string;
  summary: string;
}

export interface Catalog {
  name: string;
  endpoint: string;
  kind: "flutter" | "astro";
  packages: CatalogPackage[];
}

const here = dirname(fileURLToPath(import.meta.url));

export function contentRoot(): string {
  if (process.env.DS_CONTENT_ROOT) return resolve(process.env.DS_CONTENT_ROOT);
  const bundled = join(here, "content");
  if (existsSync(join(bundled, "AGENTS.md"))) return bundled;
  const repo = resolve(here, "..", "..");
  if (existsSync(join(repo, "AGENTS.md"))) return repo;
  return bundled;
}

function readContent(relativePath: string): string {
  const root = contentRoot();
  const full = resolve(root, relativePath);
  if (!full.startsWith(root)) throw new Error("Invalid path");
  return readFileSync(full, "utf8");
}

function listSkills(): string[] {
  const dir = join(contentRoot(), "skills");
  if (!existsSync(dir)) return [];
  return readdirSync(dir)
    .filter((name) => statSync(join(dir, name)).isDirectory())
    .sort();
}

function safeEqual(a: string, b: string): boolean {
  const left = Buffer.from(a);
  const right = Buffer.from(b);
  if (left.length !== right.length) {
    timingSafeEqual(left, left);
    return false;
  }
  return timingSafeEqual(left, right);
}

export function authorize(header: string | undefined): boolean {
  const expected = process.env.MCP_BEARER_TOKEN ?? "";
  if (!expected) return false;
  if (!header || !header.startsWith("Bearer ")) return false;
  return safeEqual(header.slice("Bearer ".length), expected);
}

function textResult(text: string) {
  return { content: [{ type: "text", text }] };
}

function hexOk(value: string): boolean {
  return /^#(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6})$/.test(value);
}

export function generateBrandTokens(catalog: Catalog, args: Record<string, unknown>) {
  const brandName = String(args.brandName ?? "Teknolab");
  const primary = String(args.primary ?? "#1D4ED8");
  const secondary = String(args.secondary ?? "#0F766E");
  const accent = String(args.accent ?? "#F59E0B");
  const surface = String(args.surface ?? "#F8FAFC");
  const fontFamily = args.fontFamily ? String(args.fontFamily) : undefined;
  for (const [field, value] of Object.entries({ primary, secondary, accent, surface })) {
    if (!hexOk(value)) throw new Error(field + " must be #RGB or #RRGGBB");
  }

  if (catalog.kind === "flutter") {
    const lines = [
      "final brand = BrandConfig.basic(",
      "  brandName: '" + brandName.replaceAll("'", "") + "',",
      "  primary: parseHexColor('" + primary + "'),",
      "  secondary: parseHexColor('" + secondary + "'),",
    ];
    if (fontFamily) lines.push("  fontFamily: '" + fontFamily.replaceAll("'", "") + "',");
    lines.push(");");
    return { brandName, primary, secondary, surface, fontFamily: fontFamily ?? null, dart: lines.join("\n") };
  }

  const typescript = [
    "export const brand = createBrandConfig({",
    "  brandName: " + JSON.stringify(brandName) + ",",
    "  primary: " + JSON.stringify(primary) + ",",
    "  secondary: " + JSON.stringify(secondary) + ",",
    "  accent: " + JSON.stringify(accent) + ",",
    "  surface: " + JSON.stringify(surface) + ",",
    "});",
  ].join("\n");
  const css = [
    ":root {",
    "  --ds-color-primary: " + primary + ";",
    "  --ds-color-secondary: " + secondary + ";",
    "  --ds-color-accent: " + accent + ";",
    "  --ds-color-surface: " + surface + ";",
    "}",
    "",
  ].join("\n");
  return { brandName, primary, secondary, accent, surface, fontFamily: fontFamily ?? null, typescript, css };
}

const tools = [
  { name: "list_packages", description: "List design-system packages.", inputSchema: { type: "object", properties: {} } },
  { name: "list_tiers", description: "List tiers and visual lines.", inputSchema: { type: "object", properties: {} } },
  { name: "get_agents_md", description: "Read the root AGENTS.md.", inputSchema: { type: "object", properties: {} } },
  { name: "list_skills", description: "List agent skills.", inputSchema: { type: "object", properties: {} } },
  {
    name: "read_skill",
    description: "Read one skill by folder name.",
    inputSchema: { type: "object", properties: { name: { type: "string" } }, required: ["name"] },
  },
  {
    name: "get_package_docs",
    description: "Read a package README.",
    inputSchema: { type: "object", properties: { package: { type: "string" } }, required: ["package"] },
  },
  {
    name: "get_starter_code",
    description: "Return starter code for a package.",
    inputSchema: { type: "object", properties: { package: { type: "string" } }, required: ["package"] },
  },
  {
    name: "generate_brand_tokens",
    description: "Generate a minimal brand-token configuration.",
    inputSchema: {
      type: "object",
      properties: {
        brandName: { type: "string" },
        primary: { type: "string" },
        secondary: { type: "string" },
        accent: { type: "string" },
        surface: { type: "string" },
        fontFamily: { type: "string" },
      },
    },
  },
];

function starterSnippet(catalog: Catalog, pkg: string): string {
  if (catalog.kind === "flutter") {
    return [
      "import 'package:ds_starter/ds_starter.dart';",
      "import 'package:flutter/material.dart';",
      "",
      "final brand = BrandConfig.basic(",
      "  brandName: 'Acme Admin',",
      "  primary: parseHexColor('#1D4ED8'),",
      "  secondary: parseHexColor('#0F766E'),",
      ");",
      "",
      "void main() {",
      "  runApp(DsStarterApp(brand: brand, home: const DsLoginPage()));",
      "}",
      "",
      "// Requested package: " + pkg,
    ].join("\n");
  }
  return [
    "import { createBrandConfig } from '@teknolabio/ds-tokens';",
    "",
    "export const brand = createBrandConfig({",
    "  brandName: 'Acme',",
    "  primary: '#1D4ED8',",
    "  secondary: '#0F766E',",
    "});",
    "",
    "// Requested package: " + pkg,
  ].join("\n");
}

function callTool(catalog: Catalog, name: string, args: Record<string, unknown>) {
  switch (name) {
    case "list_packages":
    case "list_tiers":
      return textResult(JSON.stringify(catalog.packages, null, 2));
    case "get_agents_md":
      return textResult(readContent("AGENTS.md"));
    case "list_skills":
      return textResult(JSON.stringify(listSkills(), null, 2));
    case "read_skill": {
      const skill = String(args.name ?? "");
      if (!listSkills().includes(skill)) throw new Error("Unknown skill");
      return textResult(readContent("skills/" + skill + "/SKILL.md"));
    }
    case "get_package_docs": {
      const pkg = String(args.package ?? "");
      const found = catalog.packages.find((item) => item.id === pkg);
      if (!found) throw new Error("Unknown package");
      return textResult(readContent(found.path + "/README.md"));
    }
    case "get_starter_code": {
      const pkg = String(args.package ?? catalog.packages[0]?.id ?? "");
      if (!catalog.packages.some((item) => item.id === pkg)) throw new Error("Unknown package");
      return textResult(starterSnippet(catalog, pkg));
    }
    case "generate_brand_tokens":
      return textResult(JSON.stringify(generateBrandTokens(catalog, args), null, 2));
    default:
      throw new Error("Unknown tool: " + name);
  }
}

function resources(catalog: Catalog) {
  return [
    { uri: "ds://AGENTS.md", name: "AGENTS.md", mimeType: "text/markdown" },
    ...listSkills().map((skill) => ({
      uri: "ds://skills/" + skill,
      name: skill,
      mimeType: "text/markdown",
    })),
    ...catalog.packages.map((pkg) => ({
      uri: "ds://packages/" + pkg.id,
      name: pkg.id,
      mimeType: "text/markdown",
    })),
  ];
}

function readResource(catalog: Catalog, uri: string): string {
  if (uri === "ds://AGENTS.md") return readContent("AGENTS.md");
  if (uri.startsWith("ds://skills/")) {
    const skill = uri.slice("ds://skills/".length);
    if (!listSkills().includes(skill)) throw new Error("Unknown skill");
    return readContent("skills/" + skill + "/SKILL.md");
  }
  if (uri.startsWith("ds://packages/")) {
    const id = uri.slice("ds://packages/".length);
    const found = catalog.packages.find((item) => item.id === id);
    if (!found) throw new Error("Unknown package");
    return readContent(found.path + "/README.md");
  }
  throw new Error("Unknown resource");
}

interface RpcRequest {
  jsonrpc?: string;
  id?: string | number | null;
  method?: string;
  params?: Record<string, unknown>;
}

export function handleRpc(catalog: Catalog, message: RpcRequest) {
  const id = message.id ?? null;
  const method = message.method ?? "";
  if (method.startsWith("notifications/")) return null;
  try {
    if (method === "initialize") {
      return {
        jsonrpc: "2.0",
        id,
        result: {
          protocolVersion: "2025-03-26",
          capabilities: { tools: {}, resources: {} },
          serverInfo: { name: catalog.name, version: "0.1.0" },
        },
      };
    }
    if (method === "ping") return { jsonrpc: "2.0", id, result: {} };
    if (method === "tools/list") return { jsonrpc: "2.0", id, result: { tools } };
    if (method === "tools/call") {
      const params = message.params ?? {};
      const name = String(params.name ?? "");
      const args = (params.arguments ?? {}) as Record<string, unknown>;
      return { jsonrpc: "2.0", id, result: callTool(catalog, name, args) };
    }
    if (method === "resources/list") {
      return { jsonrpc: "2.0", id, result: { resources: resources(catalog) } };
    }
    if (method === "resources/read") {
      const uri = String((message.params ?? {}).uri ?? "");
      return {
        jsonrpc: "2.0",
        id,
        result: { contents: [{ uri, mimeType: "text/markdown", text: readResource(catalog, uri) }] },
      };
    }
    return { jsonrpc: "2.0", id, error: { code: -32601, message: "Method not found" } };
  } catch (error) {
    const text = error instanceof Error ? error.message : "Tool error";
    if (method === "tools/call") {
      return { jsonrpc: "2.0", id, result: { content: [{ type: "text", text }], isError: true } };
    }
    return { jsonrpc: "2.0", id, error: { code: -32000, message: text } };
  }
}

function normalizePath(url: string): string {
  const path = url.split("?")[0] || "/";
  return path.length > 1 && path.endsWith("/") ? path.slice(0, -1) : path;
}

export function isHealthPath(path: string): boolean {
  const normalized = normalizePath(path);
  return normalized === "/health" || normalized.endsWith("/health");
}

export function isMcpPath(path: string, endpoint: string): boolean {
  const normalized = normalizePath(path);
  return normalized === "/" || normalized === endpoint || normalized.endsWith(endpoint);
}

export interface HttpResult {
  status: number;
  headers: Record<string, string>;
  body: string;
}

export function handleHttp(
  catalog: Catalog,
  method: string,
  url: string,
  headers: Record<string, string | undefined>,
  body: string,
): HttpResult {
  if (method === "GET" && isHealthPath(url)) {
    return {
      status: 200,
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ ok: true, service: catalog.name }),
    };
  }
  if (!isMcpPath(url, catalog.endpoint)) {
    return {
      status: 404,
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ error: "Not found" }),
    };
  }
  const auth = headers.authorization ?? headers.Authorization;
  if (!authorize(auth)) {
    return {
      status: 401,
      headers: { "content-type": "application/json", "www-authenticate": "Bearer" },
      body: JSON.stringify({ error: "Unauthorized" }),
    };
  }
  if (method === "GET") {
    return {
      status: 405,
      headers: { "content-type": "application/json", allow: "POST" },
      body: JSON.stringify({ error: "Use POST for MCP Streamable HTTP" }),
    };
  }
  if (method !== "POST") {
    return {
      status: 405,
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ error: "Method not allowed" }),
    };
  }

  let parsed: RpcRequest | RpcRequest[];
  try {
    parsed = JSON.parse(body || "{}") as RpcRequest | RpcRequest[];
  } catch {
    return {
      status: 400,
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        jsonrpc: "2.0",
        id: null,
        error: { code: -32700, message: "Parse error" },
      }),
    };
  }

  const messages = Array.isArray(parsed) ? parsed : [parsed];
  const responses = messages.map((message) => handleRpc(catalog, message)).filter((item) => item !== null);
  if (responses.length === 0) return { status: 202, headers: {}, body: "" };
  const payload = Array.isArray(parsed) ? responses : responses[0];
  return {
    status: 200,
    headers: { "content-type": "application/json" },
    body: JSON.stringify(payload),
  };
}

function headerMap(req: IncomingMessage): Record<string, string | undefined> {
  const out: Record<string, string | undefined> = {};
  for (const [key, value] of Object.entries(req.headers)) {
    out[key] = Array.isArray(value) ? value.join(",") : value;
  }
  return out;
}

export function createNodeServer(catalog: Catalog) {
  return createServer((req: IncomingMessage, res: ServerResponse) => {
    const chunks: Buffer[] = [];
    req.on("data", (chunk) => chunks.push(Buffer.from(chunk)));
    req.on("end", () => {
      const result = handleHttp(
        catalog,
        req.method ?? "GET",
        req.url ?? "/",
        headerMap(req),
        Buffer.concat(chunks).toString("utf8"),
      );
      res.writeHead(result.status, result.headers);
      res.end(result.body);
    });
  });
}

export interface LambdaEvent {
  rawPath?: string;
  path?: string;
  headers?: Record<string, string | undefined>;
  body?: string | null;
  isBase64Encoded?: boolean;
  requestContext?: { http?: { method?: string } };
  httpMethod?: string;
}

export function createLambdaHandler(catalog: Catalog) {
  return async (event: LambdaEvent) => {
    const method = event.requestContext?.http?.method ?? event.httpMethod ?? "GET";
    const url = event.rawPath ?? event.path ?? "/";
    const raw = event.body ?? "";
    const body = event.isBase64Encoded ? Buffer.from(raw, "base64").toString("utf8") : raw;
    const headers: Record<string, string | undefined> = {};
    for (const [key, value] of Object.entries(event.headers ?? {})) {
      headers[key.toLowerCase()] = value;
    }
    const result = handleHttp(catalog, method, url, headers, body);
    return { statusCode: result.status, headers: result.headers, body: result.body };
  };
}
