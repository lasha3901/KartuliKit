// Stems for search, G8 / S1-S4 confirmed by Lasha (2026-11-30).
// ფუძეები ძებნისთვის, G8 / S1-S4 დაადასტურა Lasha-მ (2026-11-30).
//
// Examples live in `rules/tests/grammar/noun-stems.json`. / მაგალითები `rules/tests/grammar/noun-stems.json`-შია.

import Testing
import KartuliTestSupport
@testable import KartuliGrammar

@Suite("Noun stems / სახელის ფუძეები")
struct NounStemsTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("grammar/noun-stems"))
    func shared(_ example: SharedCase) throws {
        let stems = try #require(example.input.string).kartuliNounStems
        for stem in example.expected["includes"]?.array?.compactMap(\.string) ?? [] {
            #expect(stems.contains(stem), "\(stem)")
        }
        for stem in example.expected["excludes"]?.array?.compactMap(\.string) ?? [] {
            #expect(!stems.contains(stem), "\(stem)")
        }
        if example.expected["isEmpty"]?.bool == true {
            #expect(stems.isEmpty)
        }
    }

    @Test("Every confirmed form of a noun meets its nominative / ყველა ფორმა სახელობითს ხვდება", arguments: [
        "ფაილი", "მანქანა", "რადიო", "ნოემბერი", "კომპიუტერი",
    ])
    func allForms(word: String) {
        let noun = KartuliNoun(word)
        let base = word.kartuliNounStems
        for form in KartuliNounForm.allCases {
            #expect(!noun.form(form).kartuliNounStems.isDisjoint(with: base), "\(noun.form(form))")
            #expect(!noun.plural.form(form).kartuliNounStems.isDisjoint(with: base), "\(noun.plural.form(form))")
        }
    }
}
