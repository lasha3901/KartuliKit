// Generates `js/src/<module>/rules.generated.ts` from `rules/data/<module>/*.json`.
// აგენერირებს `js/src/<module>/rules.generated.ts`-ს `rules/data/<module>/*.json`-იდან.
//
// The JSON is the only place where rules change; the package never reads JSON at run time.
// Only modules that already have a folder in `js/src` are generated.
// წესები მხოლოდ JSON-ში იცვლება; პაკეტი JSON-ს გაშვებისას არ კითხულობს.
// გენერირდება მხოლოდ ის მოდულები, რომლებსაც `js/src`-ში საქაღალდე აქვს.
//
// Usage / გამოყენება: node scripts/generate-rules.mjs [--check]

import { readFileSync, readdirSync, writeFileSync, existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const jsRoot = join(dirname(fileURLToPath(import.meta.url)), "..");
const dataRoot = join(jsRoot, "..", "rules", "data");
const checkOnly = process.argv.includes("--check");

/** `keyboard-georgian-qwerty` → `keyboardGeorgianQwerty` */
const camelCase = (name) => name.replace(/-([a-z0-9])/g, (_, c) => c.toUpperCase());

/** JSON with arrays of plain values on one line. / JSON, სადაც მარტივი მნიშვნელობების მასივი ერთ ხაზზეა. */
function format(value, indent = "") {
    const inner = indent + "  ";
    if (Array.isArray(value)) {
        if (value.every((v) => v === null || typeof v !== "object")) return JSON.stringify(value).replaceAll(",", ", ");
        if (value.every((v) => Array.isArray(v) && v.every((w) => w === null || typeof w !== "object"))) {
            return `[${value.map((v) => format(v)).join(", ")}]`;
        }
        return `[\n${value.map((v) => inner + format(v, inner)).join(",\n")}\n${indent}]`;
    }
    if (value !== null && typeof value === "object") {
        const entries = Object.entries(value);
        if (entries.length === 0) return "{}";
        return `{\n${entries.map(([k, v]) => `${inner}${JSON.stringify(k)}: ${format(v, inner)}`).join(",\n")}\n${indent}}`;
    }
    return JSON.stringify(value);
}

function generate(module) {
    const files = readdirSync(join(dataRoot, module)).filter((f) => f.endsWith(".json")).sort();
    let out = `// Generated from rules/data/${module}/*.json by js/scripts/generate-rules.mjs.\n`;
    out += "// Do not edit: change the JSON and run `npm run generate` in js/.\n";
    out += "// გენერირებულია js/scripts/generate-rules.mjs-ით. არ შეცვალო: შეცვალე JSON და გაუშვი `npm run generate`.\n";
    for (const file of files) {
        const { description, source, ...table } = JSON.parse(readFileSync(join(dataRoot, module, file), "utf8"));
        out += `\n/**\n * ${description.en}\n * ${description.ka}\n * Source / წყარო: ${source}\n */\n`;
        out += `export const ${camelCase(file.slice(0, -5))} = ${format(table)} as const;\n`;
    }
    return out;
}

let stale = [];
for (const module of readdirSync(dataRoot).sort()) {
    const target = join(jsRoot, "src", module);
    if (!existsSync(target)) continue;
    const path = join(target, "rules.generated.ts");
    const content = generate(module);
    const current = existsSync(path) ? readFileSync(path, "utf8") : null;
    if (current === content) continue;
    if (checkOnly) stale.push(path);
    else { writeFileSync(path, content); console.log(`wrote ${path}`); }
}
if (stale.length > 0) {
    console.error(`Out of date (run \`npm run generate\`) / ძველია:\n${stale.join("\n")}`);
    process.exit(1);
}
