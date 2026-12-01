// Tests for Georgian search. Rules confirmed by Lasha on 2026-11-29, word forms (G8, S1-S4) on 2026-11-30.
// ტესტები ქართული ძებნისთვის. წესები დაადასტურა Lasha-მ 2026-11-29-ს, ფორმები (G8, S1-S4) 2026-11-30-ს.
//
// Examples live in `rules/tests/search/*.json`, tables in `rules/data/search/*.json`,
// shared with the other language ports.
// მაგალითები `rules/tests/search/*.json`-შია, ცხრილები `rules/data/search/*.json`-ში,
// საერთო სხვა ენების ვერსიებთან.

import Testing
import KartuliTestSupport
@testable import KartuliSearch

/// A search with the options of a shared case. / ძებნა საერთო მაგალითის პარამეტრებით.
func search(_ example: SharedCase) -> KartuliSearch {
    KartuliSearch(options: .init(
        matchesPrefix: example.options["matchesPrefix"]?.bool ?? true,
        typoTolerance: example.options["typoTolerance"]?.string == "none" ? .none : .automatic,
        matchesWordForms: example.options["matchesWordForms"]?.bool ?? true
    ))
}

@Suite("Search / ძებნა")
struct SearchTests {
    @Test("Keys / გასაღებები", arguments: SharedRules.cases("search/key"))
    func key(_ example: SharedCase) throws {
        let text = try #require(example.input.string)
        #expect(KartuliSearch().key(for: text) == example.expected.string)
    }

    @Test("Matching / დამთხვევა", arguments: SharedRules.cases("search/matches"))
    func matches(_ example: SharedCase) throws {
        let query = try #require(example.input["query"]?.string)
        let text = try #require(example.input["text"]?.string)
        #expect(search(example).matches(query, in: text) == example.expected.bool)
    }

    @Test("Scores / ქულები", arguments: SharedRules.cases("search/score"))
    func score(_ example: SharedCase) throws {
        let query = try #require(example.input["query"]?.string)
        let text = try #require(example.input["text"]?.string)
        let expected: Double? = if case .number(let value) = example.expected { value } else { nil }
        #expect(search(example).score(query, in: text) == expected)
    }

    @Test("Ranking / რანჟირება", arguments: SharedRules.cases("search/rank"))
    func rank(_ example: SharedCase) throws {
        let query = try #require(example.input["query"]?.string)
        let items = try #require(example.input["items"]?.array).compactMap(\.string)
        #expect(items.kartuliSearch(query) { $0 } == example.expected.array?.compactMap(\.string))
    }
}

@Suite("Swift tables = shared JSON / Swift-ის ცხრილები = საერთო JSON")
struct SearchTableTests {
    @Test func queryLetters() throws {
        let data = SharedRules.json("data/search/query-letters")
        let digraphs = try #require(data["digraphs"]?.object).mapValues { $0.array?.compactMap(\.string) ?? [] }
        #expect(digraphs == SearchKeys.digraphs)
        var singles: [Character: [String]] = [:]
        for (key, value) in try #require(data["singles"]?.object) {
            singles[try #require(key.first)] = value.array?.compactMap(\.string) ?? []
        }
        #expect(singles == SearchKeys.singles)
        #expect(data["maxVariants"]?.int == SearchKeys.maxVariants)
    }

    @Test func scoring() throws {
        let data = SharedRules.json("data/search/scoring")
        func number(_ value: JSONValue?) -> Double? { if case .number(let n) = value { n } else { nil } }
        #expect(number(data["exact"]) == SearchScores.exact)
        #expect(number(data["prefix"]) == SearchScores.prefix)
        #expect(number(data["wordForm"]) == SearchScores.wordForm)
        #expect(number(data["typo"]?["base"]) == SearchScores.typo.base)
        #expect(number(data["typo"]?["step"]) == SearchScores.typo.step)
        #expect(number(data["typoInPrefix"]?["base"]) == SearchScores.typoInPrefix.base)
        #expect(number(data["typoInPrefix"]?["step"]) == SearchScores.typoInPrefix.step)
        let rows = try #require(data["automaticTypos"]?.array)
        #expect(rows.compactMap { $0["minLength"]?.int } == SearchScores.automaticTypos.map(\.minLength))
        #expect(rows.compactMap { $0["typos"]?.int } == SearchScores.automaticTypos.map(\.typos))
    }
}
