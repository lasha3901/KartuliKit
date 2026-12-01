// KartuliTypography against the shared cases in rules/tests/typography.
// KartuliTypography საერთო ტესტებით rules/tests/typography-იდან.

import { describe, test } from "node:test";
import assert from "node:assert/strict";
import {
    kartuliQuoted, kartuliTypographyFixed, kartuliTypographyIssues, kartuliWordCount, type KartuliTypographyOption,
} from "../src/typography/index.js";
import { cases, everyCaseFileIsUsed, label } from "./support.js";

describe("kartuliTypographyFixed", () => {
    for (const c of cases("typography", "fix", "typographyFixed")) {
        test(label(c), () => {
            const options: KartuliTypographyOption[] = c.options?.quotes === false ? [] : ["quotes"];
            assert.equal(kartuliTypographyFixed(c.input, options), c.expected);
        });
    }
});

describe("kartuliTypographyIssues", () => {
    for (const c of cases("typography", "issues", "typographyIssues")) {
        test(label(c), () => assert.deepEqual(kartuliTypographyIssues(c.input), c.expected));
    }
});

describe("kartuliQuoted", () => {
    for (const c of cases("typography", "quoted", "quoted")) {
        test(label(c), () => assert.equal(kartuliQuoted(c.input), c.expected));
    }
});

describe("kartuliWordCount", () => {
    for (const c of cases("typography", "word-count", "wordCount")) {
        test(label(c), () => assert.equal(kartuliWordCount(c.input), c.expected));
    }
});

// JS-only: offsets count user-perceived characters. / მხოლოდ JS: პოზიცია ხილულ სიმბოლოებს ითვლის.
test("offsets count an emoji with a modifier as one character", () => {
    const issues = kartuliTypographyIssues('👍🏽 "მამა"');
    assert.deepEqual(issues.map((issue) => issue.offset), [2, 7]);
});

everyCaseFileIsUsed("typography");
