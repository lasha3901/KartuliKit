// KartuliSearch against the shared cases in rules/tests/search.
// KartuliSearch საერთო ტესტებით rules/tests/search-იდან.

import { describe, test } from "node:test";
import assert from "node:assert/strict";
import { KartuliSearch, kartuliMatches, kartuliSearch, type KartuliSearchOptions } from "../src/search/index.js";
import { cases, everyCaseFileIsUsed, label } from "./support.js";

const search = new KartuliSearch();

describe("KartuliSearch.key", () => {
    for (const c of cases("search", "key", "searchKey")) {
        test(label(c), () => assert.equal(search.key(c.input), c.expected));
    }
});

describe("KartuliSearch.matches", () => {
    for (const c of cases("search", "matches", "searchMatches")) {
        test(label(c), () => {
            const custom = new KartuliSearch((c.options ?? {}) as KartuliSearchOptions);
            assert.equal(custom.matches(c.input.query, c.input.text), c.expected);
            if (!c.options) assert.equal(kartuliMatches(c.input.text, c.input.query), c.expected);
        });
    }
});

describe("KartuliSearch.score", () => {
    for (const c of cases("search", "score", "searchScore")) {
        test(label(c), () => {
            const score = search.score(c.input.query, c.input.text);
            if (c.expected === null) assert.equal(score, undefined);
            else assert.ok(score !== undefined && Math.abs(score - c.expected) < 1e-9, `score ${score}`);
        });
    }
});

describe("kartuliSearch", () => {
    for (const c of cases("search", "rank", "searchRank")) {
        test(label(c), () => assert.deepEqual(kartuliSearch(c.input.items, c.input.query), c.expected));
    }
    test("with by", () => {
        const cities = [{ name: "ბათუმი" }, { name: "თბილისი" }];
        assert.deepEqual(kartuliSearch(cities, "tbilisi", { by: (city) => city.name }), [{ name: "თბილისი" }]);
    });
});

everyCaseFileIsUsed("search");
