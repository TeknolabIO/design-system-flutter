import { cpSync, existsSync, mkdirSync, rmSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const serverRoot = join(here, "..");
const repoRoot = join(serverRoot, "..");
const dest = join(serverRoot, "dist", "content");

rmSync(dest, { recursive: true, force: true });
mkdirSync(dest, { recursive: true });

for (const name of ["AGENTS.md", "README.md", "skills", "packages"]) {
  const src = join(repoRoot, name);
  if (existsSync(src)) cpSync(src, join(dest, name), { recursive: true });
}
