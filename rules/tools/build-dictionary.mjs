// Builds rules/data/dictionary/words.tsv from the two source lists (see rules/data/dictionary/README.md).
// აწყობს rules/data/dictionary/words.tsv-ს ორი წყაროდან (იხ. rules/data/dictionary/README.md).
//
// Usage / გამოყენება:
//   node rules/tools/build-dictionary.mjs <dictionary-ka index.dic> <Frequency_Dictionary_GE_363_202.txt>
//
// Words = every Hunspell entry + every frequency-list form seen at least MIN_COUNT times (D5, Lasha 2026-12-01)
// + the hand-added forms of rules/data/dictionary/extra-words.json.
// Only the 33 modern Mkhedruli letters are kept. Output: "form<TAB>count", sorted by UTF-8 bytes (code points).
// სიტყვები = Hunspell-ის ყველა ჩანაწერი + სიხშირის სიის ფორმები, რომლებიც მინიმუმ MIN_COUNT-ჯერ გვხვდება.

import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const MIN_COUNT = 50;
const LETTERS = /^[ა-ჰ]+$/u;  // U+10D0...U+10F0: the 33 modern letters / თანამედროვე 33 ასო

const [dicPath, frequencyPath] = process.argv.slice(2);
if (!dicPath || !frequencyPath) {
  console.error("usage: node rules/tools/build-dictionary.mjs <index.dic> <Frequency_Dictionary_GE_363_202.txt>");
  process.exit(1);
}

const counts = new Map();
for (const line of readFileSync(frequencyPath, "utf8").split("\n")) {
  const [form, count] = line.trim().split(/\s+/);
  if (form && LETTERS.test(form) && /^\d+$/.test(count ?? "")) {
    counts.set(form, Math.max(counts.get(form) ?? 0, Number(count)));
  }
}

const words = new Map();
for (const [form, count] of counts) if (count >= MIN_COUNT) words.set(form, count);
const dic = readFileSync(dicPath, "utf8").split("\n");
for (const line of dic.slice(1)) {  // the first line is the entry count / პირველი ხაზი რაოდენობაა
  const form = line.trim().split("/")[0];
  if (form && LETTERS.test(form) && !words.has(form)) words.set(form, counts.get(form) ?? 0);
}

// Forms added by hand (Lasha), e.g. ოკ for "ok". / ხელით დამატებული ფორმები (ლაშა), მაგ. ოკ - "ok".
const extra = JSON.parse(readFileSync(fileURLToPath(new URL("../data/dictionary/extra-words.json", import.meta.url)), "utf8"));
for (const [form, count] of Object.entries(extra.words)) {
  if (!LETTERS.test(form)) throw new Error(`extra-words.json: not Mkhedruli: ${form}`);
  words.set(form, Math.max(words.get(form) ?? 0, count));
}

const sorted = [...words.keys()].sort((a, b) => Buffer.compare(Buffer.from(a), Buffer.from(b)));
const out = sorted.map((form) => `${form}\t${words.get(form)}`).join("\n") + "\n";
// The shared file, and its copy that SwiftPM bundles (a resource must be inside the target folder).
// საერთო ფაილი და მისი ასლი, რომელსაც SwiftPM აერთიანებს (resource target-ის საქაღალდეში უნდა იყოს).
for (const path of ["../data/dictionary/words.tsv", "../../swift/Sources/KartuliDictionary/Resources/words.tsv"]) {
  const target = fileURLToPath(new URL(path, import.meta.url));
  writeFileSync(target, out);
  console.log(`wrote ${target}: ${sorted.length} forms`);
}
