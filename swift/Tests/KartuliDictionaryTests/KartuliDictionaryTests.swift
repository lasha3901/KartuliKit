// Tests for informal Latin → Georgian with the word list.
// ტესტები: ლათინურიდან ქართულად სიტყვების სიით.
//
// Examples live in `rules/tests/dictionary/*.json`, shared with the other language ports.
// მაგალითები `rules/tests/dictionary/*.json`-შია, საერთო სხვა ენების ვერსიებთან.

import Foundation
import Testing
import KartuliTestSupport
@testable import KartuliDictionary

@Suite("Latin to Georgian / ლათინურიდან ქართულად")
struct InformalLatinTests {
    @Test("Shared cases: from informal Latin / საერთო მაგალითები", arguments: SharedRules.cases("dictionary/from-informal-latin"))
    func fromInformalLatin(_ example: SharedCase) throws {
        let input = try #require(example.input.string)
        #expect(input.kartuliFromInformalLatin() == example.expected.string)
    }

    @Test("Shared cases: candidates / საერთო მაგალითები: ვარიანტები", arguments: SharedRules.cases("dictionary/informal-candidates"))
    func candidates(_ example: SharedCase) throws {
        let input = try #require(example.input.string)
        let expected = try #require(example.expected.array).compactMap(\.string)
        let limit = example.options["limit"]?.int ?? 5
        #expect(input.kartuliInformalCandidates(limit: limit) == expected)
    }

    @Test("Swift table = shared JSON table / Swift-ის ცხრილი = საერთო JSON ცხრილი")
    func tableMatchesSharedData() throws {
        let data = SharedRules.json("data/dictionary/informal-letters")
        let units = try #require(data["units"]?.object).mapValues { $0.array?.compactMap(\.string) ?? [] }
        #expect(units == InformalLetters.units)
        var singles: [Character: [String]] = [:]
        for (key, value) in try #require(data["singles"]?.object) {
            singles[try #require(key.first)] = value.array?.compactMap(\.string) ?? []
        }
        #expect(singles == InformalLetters.singles)
    }
}

@Suite("Word list / სიტყვების სია")
struct WordListTests {
    let dictionary = KartuliWordList.shared

    @Test("Bundled list is loaded / ჩაშენებული სია ჩაიტვირთა")
    func loaded() {
        #expect(dictionary.count > 200_000)
    }

    @Test("Bundled copy = rules/data/dictionary/words.tsv / ჩაშენებული ასლი = საერთო ფაილი")
    func bundledCopyMatchesSharedData() throws {
        let shared = try Data(contentsOf: SharedRules.root.appendingPathComponent("data/dictionary/words.tsv"))
        let bundled = try Data(contentsOf: try #require(bundledWordsURL))
        #expect(shared == bundled, "run `node rules/tools/build-dictionary.mjs` or copy the file")
    }

    @Test("Contains and frequency / შემცველობა და სიხშირე")
    func lookup() {
        #expect(dictionary.contains("ქუდი"))
        #expect(dictionary.contains("თბილისში"))
        #expect(!dictionary.contains("ქუდიქუდი"))
        #expect(!dictionary.contains("lashasoft"))
        #expect(dictionary.frequency(of: "ქუდი") == 4561)
        #expect(dictionary.frequency(of: "კუდი") == 2173)
        #expect(dictionary.frequency(of: "ქუდიი") == nil)
    }

    @Test("A custom list / საკუთარი სია")
    func customList() {
        let small = KartuliWordList(tsv: Array("კუდი\t9\nქუდი\t1\n".utf8))
        #expect(small.count == 2)
        #expect("kudi".kartuliInformalCandidates(dictionary: small) == ["კუდი", "ქუდი"])
        #expect("kudi".kartuliFromInformalLatin(dictionary: small) == "კუდი")
        #expect("chiti".kartuliFromInformalLatin(dictionary: small) == "ჩითი")  // fallback / სიაში არ არის
    }
}
