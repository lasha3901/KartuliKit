// Tests for noun forms, number + noun, Latin words and adjectives.
// ტესტები: სახელის ფორმები, რიცხვი + სახელი, ლათინური სიტყვები, ზედსართავები.
//
// G1-G10 and A1-A3 confirmed by Lasha (2026-11-30), with the extra forms from the review of PR #13.
// Examples live in `rules/tests/grammar/*.json`, tables in `rules/data/grammar/*.json`,
// shared with the other language ports.
// G1-G10 და A1-A3 დადასტურებულია (PR #13-ის განხილვის ფორმებითაც). მაგალითები `rules/tests/grammar/*.json`-შია,
// ცხრილები `rules/data/grammar/*.json`-ში, საერთო სხვა ენების ვერსიებთან.

import Testing
import KartuliTestSupport
@testable import KartuliGrammar
import KartuliNumbers

let formIDs: [String: KartuliNounForm] = [
    "nominative": .nominative, "ergative": .ergative, "dative": .dative, "genitive": .genitive,
    "instrumental": .instrumental, "adverbial": .adverbial, "inside": .inside, "on": .on, "at": .at,
    "from": .from, "until": .until, "for": .for,
]

/// `options.form` of a case, nominative if missing. / მაგალითის `options.form`, ნაგულისხმევად nominative.
func form(_ example: SharedCase) throws -> KartuliNounForm {
    guard let id = example.options["form"]?.string else { return .nominative }
    return try #require(formIDs[id])
}

/// A noun from a JSON object: word, syncopatedStem, adjectives, plural.
/// სახელი JSON ობიექტიდან: word, syncopatedStem, adjectives, plural.
func noun(_ value: JSONValue?) throws -> KartuliNoun {
    let word = try #require(value?["word"]?.string)
    let noun = KartuliNoun(
        word,
        syncopatedStem: value?["syncopatedStem"]?.string,
        adjectives: value?["adjectives"]?.array?.compactMap(\.string) ?? []
    )
    return value?["plural"]?.bool == true ? noun.plural : noun
}

@Suite("Noun forms / სახელის ფორმები")
struct NounFormTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("grammar/noun-form"))
    func shared(_ example: SharedCase) throws {
        #expect(try noun(example.input).form(try form(example)) == example.expected.string)
    }

    @Test("Plural / მრავლობითი", arguments: SharedRules.cases("grammar/plural"))
    func plural(_ example: SharedCase) throws {
        let word = try #require(example.input.string)
        #expect(KartuliNoun(word).plural.word == example.expected.string)
    }

    @Test("Number + noun / რიცხვი + სახელი", arguments: SharedRules.cases("grammar/counted"))
    func counted(_ example: SharedCase) throws {
        let number = try #require(example.input["number"]?.int)
        let numbers: KartuliNumberStyle = example.options["numbers"]?.string == "words" ? .words : .digits
        #expect(number.kartuliCounted(try noun(example.input["noun"]), try form(example), numbers: numbers)
            == example.expected.string)
    }

    @Test("Latin words and numbers / ლათინური სიტყვები და რიცხვები", arguments: SharedRules.cases("grammar/attached"))
    func attached(_ example: SharedCase) throws {
        let word = try #require(example.input.string)
        #expect(word.kartuliAttached(try form(example)) == example.expected.string)
    }

    @Test("Adjective alone / მხოლოდ ზედსართავი", arguments: SharedRules.cases("grammar/adjective"))
    func adjective(_ example: SharedCase) throws {
        let word = try #require(example.input.string)
        #expect(word.kartuliAdjective(try form(example)) == example.expected.string)
    }
}

@Suite("Swift tables = shared JSON / Swift-ის ცხრილები = საერთო JSON")
struct GrammarTableTests {
    func rule(_ value: JSONValue?) -> FormRule? {
        guard let base = value?["base"]?.string.flatMap(FormRule.Base.init(rawValue:)),
              let ending = value?["ending"]?.string else { return nil }
        return FormRule(base, ending)
    }

    func rules(_ value: JSONValue?) throws -> [KartuliNounForm: FormRule] {
        var result: [KartuliNounForm: FormRule] = [:]
        for (id, item) in try #require(value?.object) {
            result[try #require(formIDs[id])] = try #require(rule(item))
        }
        return result
    }

    @Test func nouns() throws {
        let data = SharedRules.json("data/grammar/nouns")
        #expect(data["forms"]?.array?.compactMap(\.string).count == KartuliNounForm.allCases.count)
        let classes = try #require(data["classes"]?.array)
        #expect(classes.count == NounTables.classes.count)
        for (json, swift) in zip(classes, NounTables.classes) {
            #expect(json["id"]?.string == swift.id)
            #expect(json["finalLetters"]?.array?.compactMap { $0.string?.first } == swift.finalLetters)
            #expect(rule(json["plural"]) == swift.plural, "\(swift.id)")
            #expect(try rules(json["forms"]) == swift.forms, "\(swift.id)")
        }
        let attached = data["attached"]
        #expect(attached?["separator"]?.string == NounTables.attachedSeparator)
        #expect(attached?["plural"]?.string == NounTables.attachedPlural)
        var endings: [KartuliNounForm: String] = [:]
        for (id, ending) in try #require(attached?["endings"]?.object) {
            endings[try #require(formIDs[id])] = ending.string
        }
        #expect(endings == NounTables.attachedEndings)
        let known = try #require(data["knownStems"]?.object)
        #expect(known.mapValues { $0.string ?? "" } == NounTables.knownStems)
    }

    @Test func adjectives() throws {
        let data = SharedRules.json("data/grammar/adjectives")
        #expect(data["changingFinalLetter"]?.string?.first == NounTables.adjectiveChangingFinalLetter)
        #expect(try rules(data["forms"]) == NounTables.adjectiveForms)
    }

    @Test func nounStems() {
        let data = SharedRules.json("data/grammar/noun-stems")
        #expect(data["formEndings"]?.array?.compactMap(\.string) == NounTables.formEndings)
        #expect(data["pluralMarker"]?.string == NounTables.pluralMarker)
        #expect(data["droppedFinalVowels"]?.array?.compactMap(\.string) == NounTables.droppedFinalVowels)
        #expect(data["minimumStemLength"]?.int == NounTables.minimumStemLength)
    }
}
