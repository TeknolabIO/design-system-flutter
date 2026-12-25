import { createLambdaHandler, createNodeServer, type Catalog } from "./mcp.js";

export const catalog: Catalog = {
  name: "design-system-flutter",
  endpoint: "/design-system-flutter",
  kind: "flutter",
  packages: [
    { id: "ds_tokens", tier: "shared", line: "all", path: "packages/ds_tokens", summary: "BrandConfig and ThemeExtension builders." },
    { id: "ds_starter", tier: "restricted", line: "general", path: "packages/ds_starter", summary: "Opinionated admin and dashboard shell." },
    { id: "ds_shadcn", tier: "minimalist", line: "A", path: "packages/ds_shadcn", summary: "shadcn_ui bridge and admin shell adapter." },
    { id: "ds_mix", tier: "customizable", line: "B", path: "packages/ds_mix", summary: "Mix and Remix composable primitives." },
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
