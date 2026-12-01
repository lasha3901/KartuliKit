// KartuliCasing against the shared cases in rules/tests/casing.
// KartuliCasing საერთო ტესტებით rules/tests/casing-იდან.

import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { containsMtavruli, kartuliUppercased, type KartuliUppercasing } from "../src/casing/index.js";
import { cases, everyCaseFileIsUsed, label } from "./support.js";

describe("kartuliUppercased", () => {
    for (const c of cases("casing", "uppercase", "uppercase")) {
        test(label(c), () => {
            const georgian = c.options?.georgian as KartuliUppercasing | undefined;
            assert.equal(kartuliUppercased(c.input, georgian ? { georgian } : {}), c.expected);
        });
    }
});

// JS has no lowercase helper: the built-in toLowerCase() already does it.
// JS-ში lowercase დამხმარე არ არის: ჩაშენებული toLowerCase() უკვე ასე აკეთებს.
describe("toLowerCase", () => {
    for (const c of cases("casing", "lowercase", "lowercase")) {
        test(label(c), () => assert.equal(c.input.toLowerCase(), c.expected));
    }
});

describe("containsMtavruli", () => {
    for (const c of cases("casing", "contains-mtavruli", "containsMtavruli")) {
        test(label(c), () => assert.equal(containsMtavruli(c.input), c.expected));
    }
});

everyCaseFileIsUsed("casing");
