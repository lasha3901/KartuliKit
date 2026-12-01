// kartulikit-dictionary against the shared cases in rules/tests/dictionary.
// kartulikit-dictionary საერთო ტესტებით rules/tests/dictionary-იდან.

import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { KartuliWordList, kartuliFromInformalLatin, kartuliInformalCandidates } from "../src/index.js";
import { informalLetters } from "../src/rules.generated.js";

// .build/test/dictionary.test.js → repository root / რეპოზიტორიის ფესვი
const rules = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "..", "..", "rules");
const cases = (file: string, functionName: string): any[] => {
    const json = JSON.parse(readFileSync(join(rules, "tests", "dictionary", `${file}.json`), "utf8"));
    assert.equal(json.function, functionName);
    return json.cases;
};

describe("kartuliFromInformalLatin", () => {
    for (const c of cases("from-informal-latin", "fromInformalLatin")) {
        test(`${JSON.stringify(c.input)} → ${JSON.stringify(c.expected)}`, () => {
            assert.equal(kartuliFromInformalLatin(c.input), c.expected);
        });
    }
});

describe("kartuliInformalCandidates", () => {
    for (const c of cases("informal-candidates", "informalCandidates")) {
        test(`${JSON.stringify(c.input)} ${JSON.stringify(c.options ?? {})} → ${JSON.stringify(c.expected)}`, () => {
            assert.deepEqual(kartuliInformalCandidates(c.input, c.options?.limit ? { limit: c.options.limit } : {}), c.expected);
        });
    }
});

describe("KartuliWordList", () => {
    test("every rules/tests/dictionary file is used", () => {
        assert.deepEqual(readdirSync(join(rules, "tests", "dictionary")).sort(), ["from-informal-latin.json", "informal-candidates.json"]);
    });

    test("letter table = shared JSON", () => {
        const json = JSON.parse(readFileSync(join(rules, "data", "dictionary", "informal-letters.json"), "utf8"));
        assert.deepEqual(informalLetters, { units: json.units, singles: json.singles });
    });

    test("bundled list", () => {
        const list = KartuliWordList.shared;
        assert.ok(list.count > 200_000);
        assert.equal(list.contains("თბილისში"), true);
        assert.equal(list.contains("ქუდიქუდი"), false);
        assert.equal(list.frequency("ქუდი"), 4561);
        assert.equal(list.frequency("კუდი"), 2173);
        assert.equal(list.frequency("ქუდიი"), undefined);
    });

    test("a custom list", () => {
        const small = new KartuliWordList("კუდი\t9\nქუდი\t1\n");
        assert.equal(small.count, 2);
        assert.deepEqual(kartuliInformalCandidates("kudi", { wordList: small }), ["კუდი", "ქუდი"]);
        assert.equal(kartuliFromInformalLatin("kudi", { wordList: small }), "კუდი");
        assert.equal(kartuliFromInformalLatin("chiti", { wordList: small }), "ჩითი");
    });
});
