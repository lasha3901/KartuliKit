// KartuliNumbers against the shared cases in rules/tests/numbers.
// KartuliNumbers საერთო ტესტებით rules/tests/numbers-იდან.

import { describe, test } from "node:test";
import assert from "node:assert/strict";
import {
    KartuliMoney, kartuliAlphabeticNumeral, kartuliOrdinalShort, kartuliOrdinalWords, kartuliWords,
    type KartuliAlphabeticNumeralScript, type KartuliCurrency,
} from "../src/numbers/index.js";
import { cases, everyCaseFileIsUsed, label } from "./support.js";

const orUndefined = (value: unknown) => value ?? undefined;

describe("kartuliWords", () => {
    for (const c of cases("numbers", "cardinal-words", "cardinalWords")) {
        test(label(c), () => {
            assert.equal(kartuliWords(c.input), orUndefined(c.expected));
            assert.equal(kartuliWords(BigInt(c.input)), orUndefined(c.expected), "bigint");
        });
    }
});

describe("kartuliOrdinalWords", () => {
    for (const c of cases("numbers", "ordinal-words", "ordinalWords")) {
        test(label(c), () => assert.equal(kartuliOrdinalWords(c.input), orUndefined(c.expected)));
    }
});

describe("kartuliOrdinalShort", () => {
    for (const c of cases("numbers", "ordinal-short", "ordinalShort")) {
        test(label(c), () => assert.equal(kartuliOrdinalShort(c.input), orUndefined(c.expected)));
    }
});

describe("KartuliMoney.words", () => {
    for (const c of cases("numbers", "money-words", "moneyWords")) {
        test(label(c), () => {
            const money = KartuliMoney.fromMinorUnits(c.input.minorUnits, c.input.currency as KartuliCurrency);
            assert.equal(money.words(c.options ?? {}), orUndefined(c.expected));
        });
    }
});

describe("kartuliAlphabeticNumeral", () => {
    for (const c of cases("numbers", "alphabetic-numeral", "alphabeticNumeral")) {
        test(label(c), () => {
            const script = c.options?.script as KartuliAlphabeticNumeralScript | undefined;
            assert.equal(kartuliAlphabeticNumeral(c.input, script), orUndefined(c.expected));
        });
    }
});

// JS-only checks. / მხოლოდ JS-ის შემოწმებები.
describe("KartuliMoney", () => {
    test("constructor: major, minor and sign", () => {
        const money = new KartuliMoney(-5, 30, "lari");
        assert.equal(money.minorUnits, -530);
        assert.equal(money.major, 5);
        assert.equal(money.minor, 30);
        assert.equal(money.words(), "მინუს ხუთი ლარი და ოცდაათი თეთრი");
        assert.equal(KartuliMoney.fromMinorUnits(530, "euro").words(), "ხუთი ევრო და ოცდაათი ცენტი");
        assert.ok(KartuliMoney.fromMinorUnits(1, "lari") instanceof KartuliMoney);
    });
    test("minor outside 0...99 throws", () => {
        assert.throws(() => new KartuliMoney(5, 100, "lari"), RangeError);
        assert.throws(() => new KartuliMoney(5, -1, "lari"), RangeError);
    });
});

describe("not whole numbers", () => {
    test("give undefined", () => {
        assert.equal(kartuliWords(1.5), undefined);
        assert.equal(kartuliWords(Number.NaN), undefined);
        assert.equal(kartuliOrdinalWords(2.5), undefined);
        assert.equal(kartuliAlphabeticNumeral(1.5), undefined);
    });
});

everyCaseFileIsUsed("numbers");
