// KartuliCore against the shared cases in rules/tests/core.
// KartuliCore საერთო ტესტებით rules/tests/core-იდან.

import { describe, test } from "node:test";
import assert from "node:assert/strict";
import {
    containsGeorgian, dominantKartuliScript, isGeorgianLetter, kartuliConverted, kartuliMixedScriptWords,
    kartuliNormalized, kartuliScript, kartuliScripts, type KartuliNormalizationOption, type KartuliScript,
} from "../src/core/index.js";
import { cases, everyCaseFileIsUsed, label } from "./support.js";

describe("kartuliScripts, dominantKartuliScript", () => {
    for (const c of cases("core", "scripts", "scripts")) {
        test(label(c), () => {
            assert.equal(dominantKartuliScript(c.input), c.expected.dominant);
            if (c.expected.scripts !== undefined) {
                assert.deepEqual([...kartuliScripts(c.input)].sort(), [...c.expected.scripts].sort());
            }
        });
    }
});

describe("containsGeorgian", () => {
    for (const c of cases("core", "contains-georgian", "containsGeorgian")) {
        test(label(c), () => assert.equal(containsGeorgian(c.input), c.expected));
    }
});

describe("kartuliMixedScriptWords", () => {
    for (const c of cases("core", "mixed-script-words", "kartuliMixedScriptWords")) {
        test(label(c), () => assert.deepEqual(kartuliMixedScriptWords(c.input), c.expected));
    }
});

describe("kartuliConverted", () => {
    for (const c of cases("core", "convert-script", "kartuliConverted")) {
        test(label(c), () => assert.equal(kartuliConverted(c.input, c.options!.to as KartuliScript), c.expected));
    }
});

describe("kartuliNormalized", () => {
    for (const c of cases("core", "normalize", "normalize")) {
        test(label(c), () => {
            const options = c.options?.options as KartuliNormalizationOption[] | undefined;
            assert.equal(kartuliNormalized(c.input, options), c.expected);
        });
    }
});

// JS-only checks: single characters. / მხოლოდ JS-ის შემოწმებები: ცალკეული სიმბოლოები.
describe("kartuliScript, isGeorgianLetter", () => {
    test("letters of every script", () => {
        assert.equal(kartuliScript("ქ"), "mkhedruli");
        assert.equal(kartuliScript("Ქ"), "mtavruli");
        assert.equal(kartuliScript("Ⴕ"), "asomtavruli");
        assert.equal(kartuliScript("ⴕ"), "nuskhuri");
        assert.equal(kartuliScript("k"), "latin");
        assert.equal(kartuliScript("к"), "cyrillic");
    });
    test("no script", () => {
        for (const character of ["5", " ", "„", "჻", "ჼ", "×", ""]) {
            assert.equal(kartuliScript(character), null, JSON.stringify(character));
        }
    });
    test("isGeorgianLetter", () => {
        assert.equal(isGeorgianLetter("ა"), true);
        assert.equal(isGeorgianLetter("Ა"), true);
        assert.equal(isGeorgianLetter("a"), false);
        assert.equal(isGeorgianLetter("1"), false);
    });
});

everyCaseFileIsUsed("core");
