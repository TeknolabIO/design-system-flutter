import { createLambdaHandler, createNodeServer, type Catalog } from "./mcp.js";

export const catalog: Catalog = {
  name: "design-system-flutter",
  title: "TeknolabIO - Flutter Design System",
  endpoint: "/design-system-flutter",
  kind: "flutter",
  defaultTier: "ds_shadcn",
  defaultRule:
    "When the user asks to build a Flutter dashboard or app without specifying a design-system tier (or when inferred from conversation context), default to ds_shadcn together with ds_tokens.",
  packages: [
    { id: "ds_tokens", tier: "shared", line: "all", path: "packages/ds_tokens", summary: "BrandConfig, ThemeExtension builders, theme mode and high-contrast tokens." },
    { id: "ds_foundation", tier: "shared", line: "all", path: "packages/ds_foundation", summary: "Shared Atomic Design catalog exported by every Flutter tier." },
    { id: "ds_shadcn", tier: "minimalist", line: "A", path: "packages/ds_shadcn", summary: "Official default. Minimalist shadcn_ui bridge with ShadApp, ShadcnBrandBridge, and ShadcnAdminShellAdapter.", default: true },
    { id: "ds_starter", tier: "restricted", line: "general", path: "packages/ds_starter", summary: "Opinionated restricted admin and dashboard shell." },
    { id: "ds_mix", tier: "customizable", line: "B", path: "packages/ds_mix", summary: "Mix and Remix composable primitives for full token overrides." },
    { id: "ds_material", tier: "rapid", line: "C", path: "packages/ds_material", summary: "Material 3 presets bridged to ds_tokens." },
  ],
};

export const handler = createLambdaHandler(catalog);

const entry = process.argv[1] ?? "";
if (!process.env.AWS_LAMBDA_FUNCTION_NAME && (entry.endsWith("index.js") || process.env.MCP_STANDALONE === "1")) {
  const port = Number(process.env.PORT ?? 8787);
  createNodeServer(catalog).listen(port, () => {
    console.log("design-system-flutter MCP listening on " + port);
  });
}
