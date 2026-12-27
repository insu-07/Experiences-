import { mkdir, readFile, writeFile, copyFile } from "node:fs/promises";
import { execFileSync } from "node:child_process";

await mkdir("www/assets", { recursive: true });
await mkdir("www/vendor", { recursive: true });

execFileSync("npx", ["tailwindcss", "-i", "./src/input.css", "-o", "./www/assets/app.css", "--minify"], { stdio: "inherit" });

let html = await readFile("index.html", "utf8");
html = html.replace(/<script\\s+src=["']https:\\/\\/cdn\\.tailwindcss\\.com["']><\\/script>/i, '<link rel="stylesheet" href="./assets/app.css">');
html = html.replace(/<script\\s+src=["']https:\\/\\/cdn\\.jsdelivr\\.net\\/npm\\/chart\\.js["']><\\/script>/i, '<script src="./vendor/chart.umd.js"><\\/script>');
html = html.replace(/<script\\s+src=["']https:\\/\\/unpkg\\.com\\/lucide@latest["']><\\/script>/i, '<script src="./vendor/lucide.js"><\\/script>');
html = html.replace(/<link[^>]+fonts\\.googleapis\\.com[^>]*>/gi, "");
html = html.replace(/<link[^>]+fonts\\.gstatic\\.com[^>]*>/gi, "");
await writeFile("www/index.html", html);

await copyFile("node_modules/chart.js/dist/chart.umd.js", "www/vendor/chart.umd.js");
await copyFile("node_modules/lucide/dist/umd/lucide.js", "www/vendor/lucide.js");
