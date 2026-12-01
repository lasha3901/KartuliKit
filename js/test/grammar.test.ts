// KartuliGrammar against the shared cases in rules/tests/grammar.
// KartuliGrammar საერთო ტესტებით rules/tests/grammar-იდან.

import { describe, test } from "node:test";
import assert from "node:assert/strict";
import {
    KartuliNoun, kartuliAdjective, kartuliAttached, kartuliCounted, kartuliNounStems, type KartuliNounForm,
} from "../src/grammar/index.js";
import type { KartuliNumberStyle } from "../src/numbers/index.js";
import { cases, everyCaseFileIsUsed, label } from "./support.js";

function noun(input: { word: string; syncopatedStem?: string; adjectives?: string[]; plural?: boolean }): KartuliNoun {
    const value = new KartuliNoun(input.word, {
        ...(input.syncopatedStem ? { syncopatedStem: input.syncopatedStem } : {}),
        ...(input.adjectives ? { adjectives: input.adjectives } : {}),
    });
    return input.plural ? value.plural : value;
}

describe("KartuliNoun.form", () => {
    for (const c of cases("grammar", "noun-form", "nounForm")) {
        test(label(c), () => assert.equal(noun(c.input).form(c.options!.form as KartuliNounForm), c.expected));
    }
});

describe("KartuliNoun.plural", () => {
    for (const c of cases("grammar", "plural", "plural")) {
        test(label(c), () => assert.equal(new KartuliNoun(c.input).plural.word, c.expected));
    }
});

describe("kartuliCounted", () => {
    for (const c of cases("grammar", "counted", "counted")) {
        test(label(c), () => {
            const form = (c.options?.form ?? "nominative") as KartuliNounForm;
            const numbers = c.options?.numbers as KartuliNumberStyle | undefined;
            assert.equal(kartuliCounted(c.input.number, noun(c.input.noun), form, numbers ? { numbers } : {}), c.expected);
        });
    }
});

describe("kartuliAttached", () => {
    for (const c of cases("grammar", "attached", "attached")) {
        test(label(c), () => assert.equal(kartuliAttached(c.input, c.options!.form as KartuliNounForm), c.expected));
    }
});

describe("kartuliAdjective", () => {
    for (const c of cases("grammar", "adjective", "adjective")) {
        test(label(c), () => assert.equal(kartuliAdjective(c.input, c.options!.form as KartuliNounForm), c.expected));
    }
});

describe("kartuliNounStems", () => {
    for (const c of cases("grammar", "noun-stems", "nounStems")) {
        test(label(c), () => {
            const stems = kartuliNounStems(c.input);
            for (const stem of c.expected.includes ?? []) assert.ok(stems.has(stem), `includes ${stem}: ${[...stems]}`);
            for (const stem of c.expected.excludes ?? []) assert.ok(!stems.has(stem), `excludes ${stem}`);
            if (c.expected.isEmpty !== undefined) assert.equal(stems.size === 0, c.expected.isEmpty);
        });
    }
});

everyCaseFileIsUsed("grammar");
