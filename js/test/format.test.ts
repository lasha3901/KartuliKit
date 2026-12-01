// KartuliFormat against the shared cases in rules/tests/format.
// KartuliFormat საერთო ტესტებით rules/tests/format-იდან.

import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { KartuliPhoneNumber, formatted, kartuliGrouped } from "../src/format/index.js";
import { KartuliMoney, type KartuliCurrency } from "../src/numbers/index.js";
import { cases, everyCaseFileIsUsed, label } from "./support.js";

describe("formatted (price)", () => {
    for (const c of cases("format", "price", "formatPrice")) {
        test(label(c), () => {
            const money = KartuliMoney.fromMinorUnits(c.input.minorUnits, c.input.currency as KartuliCurrency);
            assert.equal(formatted(money, c.options ?? {}), c.expected);
        });
    }
});

describe("kartuliGrouped", () => {
    for (const c of cases("format", "grouped", "groupDigits")) {
        test(label(c), () => {
            assert.equal(kartuliGrouped(c.input), c.expected);
            assert.equal(kartuliGrouped(BigInt(c.input)), c.expected, "bigint");
        });
    }
});

describe("KartuliPhoneNumber", () => {
    for (const c of cases("format", "phone-number", "phoneNumber")) {
        test(label(c), () => {
            const number = KartuliPhoneNumber.parse(c.input);
            if (c.expected === null) { assert.equal(number, undefined); return; }
            assert.ok(number);
            const actual: Record<string, unknown> = {
                nationalNumber: number.nationalNumber, kind: number.kind, areaCode: number.areaCode,
                international: number.formatted("international"), local: number.formatted("local"), e164: number.e164,
            };
            for (const [key, value] of Object.entries(c.expected)) assert.equal(actual[key], value, key);
            assert.ok(!number.formatted().includes("-") && !number.formatted("local").includes("-"), "no dashes");
        });
    }
});

everyCaseFileIsUsed("format");
