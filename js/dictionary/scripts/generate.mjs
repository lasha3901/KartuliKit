// Generates the tables of kartulikit-dictionary from rules/data/dictionary.
// აგენერირებს kartulikit-dictionary-ის ცხრილებს rules/data/dictionary-იდან.
//
// - src/rules.generated.ts: the letter table (committed; `--check` fails if it is out of date).
//   ასოების ცხრილი (git-შია; `--check` ამოწმებს).
// - src/words.generated.ts: words.tsv as one string (~6 MB, not committed, made before every build and test).
//   words.tsv ერთ სტრიქონად (~6 MB, git-ში არ არის, იქმნება ყოველ build-სა და ტესტამდე).
//
// Usage / გამოყენება: node scripts/generate.mjs [--check]

import { readFileSync, writeFileSync, existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const data = join(root, "..", "..", "rules", "data", "dictionary");
const checkOnly = process.argv.includes("--check");

const header = (from) =>
    `// Generated from rules/data/dictionary/${from} by js/dictionary/scripts/generate.mjs.\n` +
    "// Do not edit: change the data and run `npm run generate` in js/dictionary/.\n" +
    "// გენერირებულია js/dictionary/scripts/generate.mjs-ით. არ შეცვალო: შეცვალე მონაცემები და გაუშვი `npm run generate`.\n";

const { description, source, units, singles } = JSON.parse(readFileSync(join(data, "informal-letters.json"), "utf8"));
const table = (object) =>
    "{\n" + Object.entries(object).map(([k, v]) => `  ${JSON.stringify(k)}: ${JSON.stringify(v).replaceAll(",", ", ")},`).join("\n") + "\n}";
const rules = header("informal-letters.json") +
    `\n/**\n * ${description.en}\n * ${description.ka}\n * Source / წყარო: ${source}\n */\n` +
    `export const informalLetters: { readonly units: Readonly<Record<string, readonly string[]>>; readonly singles: Readonly<Record<string, readonly string[]>> } = {\n` +
    `  units: ${table(units).replaceAll("\n", "\n  ")},\n  singles: ${table(singles).replaceAll("\n", "\n  ")},\n};\n`;

const rulesPath = join(root, "src", "rules.generated.ts");
const current = existsSync(rulesPath) ? readFileSync(rulesPath, "utf8") : null;
if (current !== rules) {
    if (checkOnly) {
        console.error(`Out of date (run \`npm run generate\`) / ძველია: ${rulesPath}`);
        process.exit(1);
    }
    writeFileSync(rulesPath, rules);
    console.log(`wrote ${rulesPath}`);
}

if (!checkOnly) {
    const words = readFileSync(join(data, "words.tsv"), "utf8");
    writeFileSync(join(root, "src", "words.generated.ts"),
        header("words.tsv") + "// Credits / ავტორები: NOTICE.\n\n" +
        `/** \`form<TAB>count\` lines sorted by code points. / \`ფორმა<TAB>რაოდენობა\` ხაზები. */\nexport const wordsTSV: string = ${JSON.stringify(words)};\n`);
}
