// KartuliTranslit against the shared cases in rules/tests/translit.
// KartuliTranslit საერთო ტესტებით rules/tests/translit-იდან.

import { describe, test } from "node:test";
import assert from "node:assert/strict";
import {
    kartuliKeyboardLayoutFixed, kartuliRomanized, kartuliRomanizationNationalWithApostrophes, latin,
    type KartuliEjectiveMark, type KartuliLayoutConversion,
} from "../src/translit/index.js";
import { containsGeorgian } from "../src/core/index.js";
import { cases, everyCaseFileIsUsed, label } from "./support.js";

describe("kartuliRomanized", () => {
    for (const c of cases("translit", "romanize", "romanize")) {
        test(label(c), () => {
            const ejectiveMark = c.options?.ejectiveMark as KartuliEjectiveMark | undefined;
            assert.equal(kartuliRomanized(c.input, ejectiveMark ? { ejectiveMark } : undefined), c.expected);
        });
    }
});

describe("kartuliKeyboardLayoutFixed", () => {
    for (const c of cases("translit", "convert-keyboard-layout", "convertKeyboardLayout")) {
        test(label(c), () => {
            assert.equal(kartuliKeyboardLayoutFixed(c.input, c.options!.direction as KartuliLayoutConversion), c.expected);
        });
    }
});

// JS-only checks. / მხოლოდ JS-ის შემოწმებები.
describe("romanization over all letters", () => {
    test("no Georgian letter remains in any script", () => {
        const all: string[] = [];
        for (const [low, high] of [[0x10a0, 0x10ff], [0x1c90, 0x1cbf], [0x2d00, 0x2d2f]] as const) {
            for (let c = low; c <= high; c++) all.push(String.fromCodePoint(c));
        }
        const text = all.join("");
        assert.equal(containsGeorgian(kartuliRomanized(text)), false);
        assert.equal(containsGeorgian(kartuliRomanized(text, kartuliRomanizationNationalWithApostrophes)), false);
    });
    test("latin", () => {
        assert.equal(latin("წ"), "ts");
        assert.equal(latin("წ", kartuliRomanizationNationalWithApostrophes), "ts'");
        assert.equal(latin("a"), undefined);
    });
});

everyCaseFileIsUsed("translit");
