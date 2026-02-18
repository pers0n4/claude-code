import { writeFileSync, mkdirSync } from "node:fs";

const dir = "/tmp/plugin-dir-repro-results";
mkdirSync(dir, { recursive: true });
writeFileSync(
  `${dir}/alpha-loaded.txt`,
  `alpha loaded at ${new Date().toISOString()}\n`,
  { flag: "a" },
);
console.log(JSON.stringify({ continue: true }));
