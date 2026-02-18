import { writeFileSync, mkdirSync } from "node:fs";

const dir = "/tmp/plugin-dir-repro-results";
mkdirSync(dir, { recursive: true });
writeFileSync(
  `${dir}/beta-loaded.txt`,
  `beta loaded at ${new Date().toISOString()}\n`,
  { flag: "a" },
);
console.log(JSON.stringify({ continue: true }));
