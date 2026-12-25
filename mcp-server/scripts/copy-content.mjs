import { cpSync, existsSync, mkdirSync, readdirSync, rmSync, statSync, writeFileSync } from "node:fs";
import { dirname, join, relative } from "node:path";
import { fileURLToPath } from "node:url";

// Copies only documentation and source files into the server bundle so the
// Lambda reads everything from its own local directory (no external fetches).
const here = dirname(fileURLToPath(import.meta.url));
const serverRoot = join(here, "..");
const repoRoot = join(serverRoot, "..");

const EXCLUDED_DIRS = new Set([
  ".dart_tool",
  "build",
  "node_modules",
  "dist",
  ".astro",
  ".git",
  "coverage",
]);
const EXCLUDED_FILES = new Set(["pubspec.lock", "package-lock.json", ".DS_Store"]);

function copyFiltered(src, dest) {
  const stat = statSync(src);
  if (stat.isDirectory()) {
    mkdirSync(dest, { recursive: true });
    for (const name of readdirSync(src)) {
      if (EXCLUDED_DIRS.has(name)) continue;
      copyFiltered(join(src, name), join(dest, name));
    }
    return;
  }
  const base = relative(repoRoot, src).split("/").pop();
  if (EXCLUDED_FILES.has(base)) return;
  cpSync(src, dest);
}

function fillContent(dest) {
  rmSync(dest, { recursive: true, force: true });
  mkdirSync(dest, { recursive: true });
  for (const name of ["AGENTS.md", "README.md", "skills", "packages"]) {
    const src = join(repoRoot, name);
    if (existsSync(src)) copyFiltered(src, join(dest, name));
  }
}

fillContent(join(serverRoot, "dist", "content"));

if (process.argv.includes("--lambda")) {
  const { build } = await import("esbuild");
  const out = join(serverRoot, "lambda-bundle");
  rmSync(out, { recursive: true, force: true });
  mkdirSync(out, { recursive: true });
  await build({
    entryPoints: [join(serverRoot, "src", "index.ts")],
    bundle: true,
    platform: "node",
    target: "node22",
    format: "cjs",
    outfile: join(out, "index.js"),
    minify: false,
    sourcemap: false,
    logLevel: "warning",
    // Keep the AWS SDK external only if desired; bundling it makes the asset self-contained.
  });
  writeFileSync(join(out, "package.json"), JSON.stringify({ name: "mcp-lambda", private: true, main: "index.js" }, null, 2) + "\n");
  fillContent(join(out, "content"));
  console.log("lambda bundle written to " + relative(process.cwd(), out));
}
