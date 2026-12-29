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
  default?: boolean;
}

export interface Catalog {
  name: string;
  /** Official display name advertised as serverInfo.title and in the WWW-Authenticate realm. */
  title: string;
  endpoint: string;
  kind: "flutter" | "astro";
  defaultTier: string;
  defaultRule: string;
  packages: CatalogPackage[];
}

export const MAX_BODY_BYTES = 256 * 1024;
export const SUPPORTED_PROTOCOL_VERSIONS = ["2025-03-26", "2025-06-18", "2025-11-25"] as const;
export const LATEST_PROTOCOL_VERSION = "2025-11-25";
const CALL_TIMEOUT_MS = 3000;
const MAX_CONCURRENT = 16;

// Works for both the ESM build (tsc) and the CommonJS Lambda bundle (esbuild).
declare const __dirname: string | undefined;
const here: string =
  typeof __dirname === "string" ? __dirname : dirname(fileURLToPath(import.meta.url));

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

function skillDescription(skill: string): string {
  const text = readContent("skills/" + skill + "/SKILL.md");
  const match = text.match(/^---\n([\s\S]*?)\n---/);
  if (!match) return "Follow the " + skill + " skill.";
  const line = match[1].split("\n").find((item) => item.startsWith("description:"));
  if (!line) return "Follow the " + skill + " skill.";
  return line.slice("description:".length).trim().replace(/^["']|["']$/g, "");
}

function serverInstructions(catalog: Catalog): string {
  if (catalog.kind === "flutter") {
    return [
      "This is the official TeknolabIO Flutter Design System MCP (TeknolabIO/design-system-flutter).",
      "The official default tier is ds_shadcn for any multiplatform Flutter app, admin tool, or dashboard unless the user explicitly chooses another tier.",
      "Call get_agents_md and list_tiers first, then get_package_docs, get_starter_code, list_skills/read_skill, and generate_brand_tokens.",
      "Visual references: https://design-system.teknolab.io/flutter/examples/shadcn/ and https://design-system.teknolab.io/flutter/widgetbook/shadcn/.",
      "Architecture specs and implementer handoffs must explicitly include the repository TeknolabIO/design-system-flutter, the default tier ds_shadcn, dependencies, brand tokens, and the AGENTS.md and skills/ rules.",
      "Side navigation: use DsAppShell or DsSideNavPanel for submenus (DsNavItem.children), controlled selection with two-way DsTabs sync, expanded and large-icon rail styles, drag resizing, the style toggle versus auto width, hide/restore, and railSubmenuBehavior (DsRailSubmenuBehavior.flyout by default, or expandInline). See 'Side navigation: submenus, styles, resizing and hiding' in AGENTS.md and the apply-flutter-admin-shell skill.",
      "Settings: use DsSettingsTemplate for parameter settings; pass embedded: true to place it inside DsSectionTemplate or a tab body (for example the Parameters tab of a Setup page). Use DsCatalogButton or DsButton instead of raw Material buttons, and DsButton leading for logo buttons. See 'Settings templates, catalog buttons and leading button widgets' in AGENTS.md.",
      "Form fields: DsCatalogTextField and DsTextField accept enabled (default true), readOnly (default false), minLines (default null) and maxLines (default 1; above 1 or null is multiline). DsSelect, DsSwitch, DsCheckbox, DsRadio, DsRadioGroup, DsSegmentedControl, DsQuantityStepper, DsDateTimePicker and DsFileDrop accept enabled (default true). Use enabled: false for inherited values and readOnly: true for immutable IDs. See 'Form field states: disabled, read-only and multiline' in AGENTS.md.",
      "Selects: DsSelect.style (DsFieldStyle, default labelAbove) accepts DsFieldStyle.outlined for the DsTextField look with a floating label, plus helper and errorText, so selects align with text fields in a grid. See 'DsSelect outlined style' in AGENTS.md.",
      "Stepper: DsStepper.labelPosition (DsStepLabelPosition, default right) accepts top, bottom, left and right. top and bottom centre the label and wrap it onto up to two lines instead of ellipsizing. See 'DsStepper label position' in AGENTS.md.",
      "Localizable labels: DsOnboardingTemplate.stepLabelBuilder (current is 1-based, default STEP X OF Y) and label parameters on DsOnboardingPage, DsLoginPage, DsFilterBar, DsErrorState, DsDetailTemplate and DsCatalogTable keep the current English defaults. See 'Localizable labels' in AGENTS.md.",
      "Locale-aware calendar: DsDateTimePicker.locale overrides DsLocaleScope, then the app locale, then the platform locale, then en_US. Month names, weekday names, first day of week and displayed date/time follow intl. Tooltips use MaterialLocalizations when present. See Locale-aware calendar and tooltips in AGENTS.md.",
      "The same guidance is available as MCP prompts: use-default-design-system plus one prompt per skill (prompts/list and prompts/get).",
    ].join(" ");
  }
  return [
    "This is the official TeknolabIO Astro + Three.js Design System MCP (TeknolabIO/design-system-astro-threejs).",
    "The official default tier is ds-astro-three for any single landing page with parallax / 3D hero unless the user explicitly chooses another tier.",
    "Call get_agents_md and list_tiers first, then get_package_docs, get_starter_code, list_skills/read_skill, and generate_brand_tokens.",
    "Visual references: https://design-system.teknolab.io/astro-threejs/examples/astro-three/ and https://design-system.teknolab.io/astro-threejs/catalog/.",
    "Architecture specs and implementer handoffs must explicitly include the repository TeknolabIO/design-system-astro-threejs, the default tier ds-astro-three, dependencies, brand tokens, and the AGENTS.md and skills/ rules.",
    "The same guidance is available as MCP prompts: use-default-design-system plus one prompt per skill (prompts/list and prompts/get).",
  ].join(" ");
}

function promptMessage(description: string, text: string) {
  return {
    description,
    messages: [{ role: "user", content: { type: "text", text } }],
  };
}

function listPrompts(catalog: Catalog) {
  const prompts = [
    {
      name: "use-default-design-system",
      description:
        "Adopt the official TeknolabIO default design system (" + catalog.defaultTier + ") unless the user explicitly chooses another tier.",
    },
  ];
  for (const skill of listSkills()) {
    prompts.push({
      name: "skill-" + skill,
      description: skillDescription(skill),
    });
  }
  return prompts;
}

function getPrompt(catalog: Catalog, name: string) {
  if (name === "use-default-design-system") {
    return promptMessage(
      "Adopt the official TeknolabIO default design system (" + catalog.defaultTier + ") unless the user explicitly chooses another tier.",
      serverInstructions(catalog),
    );
  }
  if (name.startsWith("skill-")) {
    const skill = name.slice("skill-".length);
    if (!listSkills().includes(skill)) throw new Error("Unknown prompt: " + name);
    const description = skillDescription(skill);
    const body = readContent("skills/" + skill + "/SKILL.md");
    return promptMessage(
      description,
      "Follow this TeknolabIO design-system skill (" + skill + "). Official default tier unless the user explicitly chooses another: " + catalog.defaultTier + ".\n\n" + body,
    );
  }
  throw new Error("Unknown prompt: " + name);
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

// ---------------------------------------------------------------------------
// Bearer token source: SSM SecureString (cached per cold start), falling back
// to MCP_BEARER_TOKEN for local development. Fail-closed when neither works.
// ---------------------------------------------------------------------------

type TokenState = { configured: true; token: string } | { configured: false };

let cachedToken: Promise<TokenState> | undefined;

async function fetchSsmParameter(name: string): Promise<string> {
  const mod = (await import("@aws-sdk/client-ssm")) as typeof import("@aws-sdk/client-ssm");
  const client = new mod.SSMClient({});
  try {
    const out = await client.send(new mod.GetParameterCommand({ Name: name, WithDecryption: true }));
    return out.Parameter?.Value ?? "";
  } finally {
    client.destroy();
  }
}

async function loadToken(): Promise<TokenState> {
  const paramName = (process.env.MCP_BEARER_TOKEN_SSM_PARAM ?? "").trim();
  if (paramName) {
    try {
      const value = (await fetchSsmParameter(paramName)).trim();
      if (value) return { configured: true, token: value };
      console.error("bearer token parameter is empty");
    } catch (error) {
      const name = error instanceof Error ? error.name : "Error";
      console.error("failed to load bearer token parameter: " + name);
    }
    // Do not cache failures so a transient SSM error can recover on the next call.
    cachedToken = undefined;
    return { configured: false };
  }
  const local = (process.env.MCP_BEARER_TOKEN ?? "").trim();
  if (local) return { configured: true, token: local };
  cachedToken = undefined;
  return { configured: false };
}

export function getTokenState(): Promise<TokenState> {
  if (!cachedToken) cachedToken = loadToken();
  return cachedToken;
}

export function resetTokenCacheForTests(): void {
  cachedToken = undefined;
}

function bearerFromHeader(header: string | undefined): string | null {
  if (!header) return null;
  const match = /^Bearer\s+(.+)$/i.exec(header.trim());
  if (!match) return null;
  return match[1].trim();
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

// Every tool only reads bundled design-system content or computes values in memory,
// so all tools are advertised as read-only to MCP clients.
const READ_ONLY_ANNOTATIONS = {
  readOnlyHint: true,
  destructiveHint: false,
  idempotentHint: true,
  openWorldHint: false,
} as const;

const toolDefinitions = [
  { name: "list_packages", description: "List design-system packages.", inputSchema: { type: "object", properties: {} } },
  { name: "list_tiers", description: "List tiers, visual lines, and the official default tier rule.", inputSchema: { type: "object", properties: {} } },
  {
    name: "recommend_tier",
    description: "Recommend the best design-system tier based on user context, falling back to the official default tier when unspecified.",
    inputSchema: {
      type: "object",
      properties: {
        context: { type: "string", description: "Optional description of what the user wants to build." },
        preference: { type: "string", description: "Optional explicit tier preference (starter, minimalist, customizable, rapid)." },
      },
    },
  },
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

const tools = toolDefinitions.map((tool) => ({ ...tool, annotations: READ_ONLY_ANNOTATIONS }));

function recommendTier(catalog: Catalog, args: Record<string, unknown>) {
  const text = (String(args.preference ?? "") + " " + String(args.context ?? "")).toLowerCase();
  let recommended = catalog.defaultTier;
  let reason = catalog.defaultRule;
  if (catalog.kind === "flutter") {
    if (/\b(mix|remix|bespoke|custom primitive|full token)\b/.test(text)) {
      recommended = "ds_mix";
      reason = "Selected ds_mix for bespoke composable primitives and full token overrides.";
    } else if (/\b(material|m3|material 3)\b/.test(text)) {
      recommended = "ds_material";
      reason = "Selected ds_material for rapid Material 3 catalog presets.";
    } else if (/\b(starter|restricted|fixed)\b/.test(text)) {
      recommended = "ds_starter";
      reason = "Selected ds_starter for a restricted fixed-structure admin starter.";
    } else if (/\b(shadcn|minimal)\b/.test(text)) {
      recommended = "ds_shadcn";
      reason = "Selected ds_shadcn (official default) for a clean minimalist shadcn_ui dashboard/app.";
    }
  } else {
    if (/\b(custom|webgl|shader|bespoke)\b/.test(text)) {
      recommended = "ds-custom-webgl";
      reason = "Selected ds-custom-webgl for bespoke Three.js and WebGL scenes.";
    } else if (/\b(preset|scroll-driven|rapid)\b/.test(text)) {
      recommended = "ds-parallax-presets";
      reason = "Selected ds-parallax-presets for rapid CSS scroll-driven parallax presets.";
    } else if (/\b(starter|restricted|fixed)\b/.test(text)) {
      recommended = "ds-starter";
      reason = "Selected ds-starter for a restricted fixed-structure landing page.";
    } else if (/\b(astro-three|supercash|editorial|minimal)\b/.test(text)) {
      recommended = "ds-astro-three";
      reason = "Selected ds-astro-three (official default) for the Supercash-style dark editorial Astro + Three.js landing page.";
    }
  }
  const sharedPkg = catalog.kind === "flutter" ? "ds_tokens" : "ds-tokens";
  return {
    recommendedTier: recommended,
    isDefault: recommended === catalog.defaultTier,
    defaultTier: catalog.defaultTier,
    requiredPackages: [sharedPkg, recommended],
    reason,
  };
}

function starterSnippet(catalog: Catalog, pkg: string): string {
  if (catalog.kind === "flutter") {
    if (pkg === "ds_shadcn") {
      return [
        "import 'package:ds_shadcn/ds_shadcn.dart';",
        "import 'package:ds_tokens/ds_tokens.dart';",
        "import 'package:flutter/material.dart';",
        "import 'package:shadcn_ui/shadcn_ui.dart';",
        "",
        "final brand = BrandConfig.basic(",
        "  brandName: 'Acme Admin',",
        "  primary: parseHexColor('#1D4ED8'),",
        "  secondary: parseHexColor('#0F766E'),",
        ");",
        "",
        "// Side menu with submenus, resizing, style toggle and hide/restore:",
        "// DsAppShell(title: 'Portal', navItems: items, selectedNavId: selected,",
        "//   onNavSelected: (id) => setState(() => selected = id),",
        "//   railSubmenuBehavior: DsRailSubmenuBehavior.flyout, body: body)",
        "// Groups use DsNavItem(id: 'network', label: 'Network', icon: Icons.hub_outlined, children: [...]).",
        "// Full guide: AGENTS.md, section 'Side navigation: submenus, styles, resizing and hiding'.",
        "",
        "// Settings inside a page with tabs: DsSectionTemplate(title: 'Setup', toolbar: tabs,",
        "//   child: DsSettingsTemplate(embedded: true, title: 'Parameters', sections: sections,",
        "//     selectedSectionId: section, onSectionSelected: (id) => setState(() => section = id), onSave: save))",
        "// Logo buttons: DsButton(label: 'Continue with GitHub', variant: DsButtonVariant.outline, leading: githubLogo, onPressed: signIn).",
        "// Full guide: AGENTS.md, section 'Settings templates, catalog buttons and leading button widgets'.",
        "// Disabled inherited field: DsTextField(label: 'VFS cache max size', controller: c, enabled: customized)",
        "// Multiline / read-only: DsCatalogTextField(label: 'Prompt', minLines: 3, maxLines: 8); DsCatalogTextField(label: 'Node Group ID', readOnly: true)",
        "// Full guide: AGENTS.md, section 'Form field states: disabled, read-only and multiline'.",
        "// Outlined select aligned with text fields: DsSelect<String>(label: 'VFS cache mode', style: DsFieldStyle.outlined, value: mode, enabled: customized, onChanged: ..., items: ...)",
        "// Stepper labels below the circles: DsStepper(steps: steps, currentIndex: step, labelPosition: DsStepLabelPosition.bottom)",
        "",
        "void main() {",
        "  runApp(ShadApp(",
        "    theme: ShadcnBrandBridge.lightTheme(brand),",
        "    darkTheme: ShadcnBrandBridge.darkTheme(brand),",
        "    home: const Placeholder(), // Mount ShadcnAdminShellAdapter here",
        "  ));",
        "}",
      ].join("\n");
    }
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
    "// Requested package: " + pkg + " (official default: " + catalog.defaultTier + ")",
  ].join("\n");
}

function callTool(catalog: Catalog, name: string, args: Record<string, unknown>) {
  switch (name) {
    case "list_packages":
      return textResult(JSON.stringify(catalog.packages, null, 2));
    case "list_tiers":
      return textResult(JSON.stringify({ defaultTier: catalog.defaultTier, defaultRule: catalog.defaultRule, tiers: catalog.packages }, null, 2));
    case "recommend_tier":
      return textResult(JSON.stringify(recommendTier(catalog, args), null, 2));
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

function negotiateProtocol(params: Record<string, unknown> | undefined): string {
  const requested = params?.protocolVersion;
  if (typeof requested === "string" && (SUPPORTED_PROTOCOL_VERSIONS as readonly string[]).includes(requested)) {
    return requested;
  }
  return LATEST_PROTOCOL_VERSION;
}

export function handleRpc(catalog: Catalog, message: RpcRequest) {
  const id = message.id ?? null;
  const method = message.method ?? "";
  try {
    if (method === "initialize") {
      return {
        jsonrpc: "2.0",
        id,
        result: {
          protocolVersion: negotiateProtocol(message.params),
          capabilities: { tools: {}, resources: {}, prompts: {} },
          serverInfo: { name: catalog.name, title: catalog.title, version: "0.3.0" },
          instructions: serverInstructions(catalog),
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
    if (method === "prompts/list") {
      return { jsonrpc: "2.0", id, result: { prompts: listPrompts(catalog) } };
    }
    if (method === "prompts/get") {
      const name = String((message.params ?? {}).name ?? "");
      return { jsonrpc: "2.0", id, result: getPrompt(catalog, name) };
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

export function isHealthPath(path: string, endpoint: string): boolean {
  const normalized = normalizePath(path);
  return normalized === "/health" || normalized === endpoint + "/health";
}

export function isMcpPath(path: string, endpoint: string): boolean {
  const normalized = normalizePath(path);
  return normalized === "/" || normalized === endpoint || normalized === endpoint + "/mcp";
}

export interface HttpResult {
  status: number;
  headers: Record<string, string>;
  body: string;
}

const SECURITY_HEADERS: Record<string, string> = {
  "cache-control": "no-store",
  "x-content-type-options": "nosniff",
};

function json(status: number, payload: unknown, extra: Record<string, string> = {}): HttpResult {
  return {
    status,
    headers: { ...SECURITY_HEADERS, "content-type": "application/json", ...extra },
    body: JSON.stringify(payload),
  };
}

function rpcError(status: number, code: number, message: string, extra: Record<string, string> = {}): HttpResult {
  return json(status, { jsonrpc: "2.0", id: null, error: { code, message } }, extra);
}

function unauthorized(catalog: Catalog): HttpResult {
  // Plain RFC 6750 challenge: no resource_metadata or OAuth parameters, so
  // clients keep detecting the API key sign-in method.
  return json(401, { error: "Unauthorized" }, { "www-authenticate": 'Bearer realm="' + catalog.title + '"' });
}

function acceptsJson(accept: string | undefined): boolean {
  if (!accept || accept.trim() === "") return true;
  const lower = accept.toLowerCase();
  return lower.includes("application/json") || lower.includes("text/event-stream") || lower.includes("*/*");
}

function originAllowed(headers: Record<string, string | undefined>): boolean {
  const origin = headers.origin;
  if (!origin) return true;
  const allowed = (process.env.MCP_ALLOWED_ORIGINS ?? "")
    .split(",")
    .map((item) => item.trim())
    .filter(Boolean);
  if (allowed.includes(origin)) return true;
  try {
    const parsed = new URL(origin);
    const host = headers.host ?? headers[":authority"] ?? "";
    return host !== "" && parsed.host.toLowerCase() === host.toLowerCase();
  } catch {
    return false;
  }
}

let activeCalls = 0;

export async function handleHttp(
  catalog: Catalog,
  method: string,
  url: string,
  rawHeaders: Record<string, string | undefined>,
  body: string | Buffer,
): Promise<HttpResult> {
  const headers: Record<string, string | undefined> = {};
  for (const [key, value] of Object.entries(rawHeaders)) headers[key.toLowerCase()] = value;
  const upperMethod = method.toUpperCase();

  if (upperMethod === "GET" && isHealthPath(url, catalog.endpoint)) {
    return json(200, { ok: true, service: catalog.name });
  }
  if (!isMcpPath(url, catalog.endpoint)) {
    return json(404, { error: "Not found" });
  }

  const tokenState = await getTokenState();
  if (!tokenState.configured) {
    return json(503, { error: "Service unavailable" });
  }
  const presented = bearerFromHeader(headers.authorization);
  if (presented === null || !safeEqual(presented, tokenState.token)) {
    return unauthorized(catalog);
  }

  if (!originAllowed(headers)) {
    return json(403, { error: "Origin denied" });
  }
  if (upperMethod !== "POST") {
    return json(405, { error: "Use POST for MCP Streamable HTTP" }, { allow: "POST" });
  }

  const protocolHeader = headers["mcp-protocol-version"];
  if (protocolHeader && !(SUPPORTED_PROTOCOL_VERSIONS as readonly string[]).includes(protocolHeader.trim())) {
    return rpcError(400, -32600, "Unsupported MCP-Protocol-Version");
  }

  const contentType = (headers["content-type"] ?? "").split(";")[0].trim().toLowerCase();
  if (contentType !== "application/json") {
    return rpcError(415, -32600, "Content-Type must be application/json");
  }
  if (!acceptsJson(headers.accept)) {
    return rpcError(406, -32600, "Accept must include application/json or text/event-stream");
  }

  const bodyBuffer = Buffer.isBuffer(body) ? body : Buffer.from(body, "utf8");
  if (bodyBuffer.byteLength > MAX_BODY_BYTES) {
    return rpcError(413, -32600, "Request body too large");
  }

  let parsed: unknown;
  try {
    parsed = JSON.parse(bodyBuffer.toString("utf8") || "");
  } catch {
    return rpcError(400, -32700, "Parse error");
  }
  if (Array.isArray(parsed)) {
    return rpcError(400, -32600, "Batch requests are not supported");
  }
  if (parsed === null || typeof parsed !== "object") {
    return rpcError(400, -32600, "Invalid Request");
  }
  const message = parsed as RpcRequest;
  if (message.jsonrpc !== "2.0" || typeof message.method !== "string") {
    // A JSON-RPC response from the client has no method; acknowledge it.
    if (message.jsonrpc === "2.0" && ("result" in message || "error" in message)) {
      return { status: 202, headers: { ...SECURITY_HEADERS }, body: "" };
    }
    return rpcError(400, -32600, "Invalid Request");
  }

  const isNotification = !("id" in message) || message.id === undefined;
  if (isNotification || message.method.startsWith("notifications/")) {
    return { status: 202, headers: { ...SECURITY_HEADERS }, body: "" };
  }

  if (activeCalls >= MAX_CONCURRENT) {
    return json(503, { error: "Too many concurrent requests" }, { "retry-after": "1" });
  }
  activeCalls++;
  try {
    const response = await Promise.race([
      Promise.resolve().then(() => handleRpc(catalog, message)),
      new Promise<null>((resolveTimeout) => setTimeout(() => resolveTimeout(null), CALL_TIMEOUT_MS)),
    ]);
    if (response === null) {
      return rpcError(504, -32000, "Request timed out");
    }
    return json(200, response);
  } finally {
    activeCalls--;
  }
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
    let size = 0;
    let tooLarge = false;
    req.on("data", (chunk: Buffer) => {
      size += chunk.length;
      if (size > MAX_BODY_BYTES) {
        tooLarge = true;
        return;
      }
      chunks.push(Buffer.from(chunk));
    });
    req.on("end", () => {
      const body = tooLarge ? Buffer.alloc(MAX_BODY_BYTES + 1) : Buffer.concat(chunks);
      handleHttp(catalog, req.method ?? "GET", req.url ?? "/", headerMap(req), body)
        .then((result) => {
          res.writeHead(result.status, result.headers);
          res.end(result.body);
        })
        .catch(() => {
          res.writeHead(500, { ...SECURITY_HEADERS, "content-type": "application/json" });
          res.end(JSON.stringify({ error: "Internal error" }));
        });
    });
  });
}

export interface LambdaEvent {
  rawPath?: string;
  path?: string;
  headers?: Record<string, string | undefined>;
  body?: string | null;
  isBase64Encoded?: boolean;
  requestContext?: { http?: { method?: string }; domainName?: string };
  httpMethod?: string;
}

export function createLambdaHandler(catalog: Catalog) {
  return async (event: LambdaEvent) => {
    const method = event.requestContext?.http?.method ?? event.httpMethod ?? "GET";
    const url = event.rawPath ?? event.path ?? "/";
    const raw = event.body ?? "";
    const body = event.isBase64Encoded ? Buffer.from(raw, "base64") : Buffer.from(raw, "utf8");
    const headers: Record<string, string | undefined> = {};
    for (const [key, value] of Object.entries(event.headers ?? {})) {
      headers[key.toLowerCase()] = value;
    }
    const result = await handleHttp(catalog, method, url, headers, body);
    return {
      statusCode: result.status,
      headers: result.headers,
      body: result.body,
      isBase64Encoded: false,
    };
  };
}
