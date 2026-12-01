// Tests for the National System (2002) romanization.
// ტესტები: ეროვნული სისტემის (2002) რომანიზაცია.
//
// Examples live in `rules/tests/translit/romanize.json`, shared with the other language ports.
// მაგალითები `rules/tests/translit/romanize.json`-შია, საერთო სხვა ენების ვერსიებთან.

import Testing
import KartuliCore
import KartuliTestSupport
@testable import KartuliTranslit

@Suite("National romanization (2002) / ეროვნული რომანიზაცია (2002)")
struct RomanizationTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("translit/romanize"))
    func shared(_ example: SharedCase) throws {
        let mark: KartuliRomanization.EjectiveMark = switch example.options["ejectiveMark"]?.string ?? "none" {
        case "apostrophe": .apostrophe
        case "typographicApostrophe": .typographicApostrophe
        default: .none
        }
        let input = try #require(example.input.string)
        #expect(input.kartuliRomanized(KartuliRomanization(ejectiveMark: mark)) == example.expected.string)
    }

    @Test("Swift table = shared JSON table / Swift-ის ცხრილი = საერთო JSON ცხრილი")
    func tableMatchesSharedData() throws {
        let data = SharedRules.json("data/translit/romanization")
        func entries(_ key: String) throws -> [Unicode.Scalar: KartuliRomanization.Entry] {
            var result: [Unicode.Scalar: KartuliRomanization.Entry] = [:]
            for item in try #require(data[key]?.array) {
                let georgian = try #require(item["georgian"]?.string?.unicodeScalars.first)
                let latin = try #require(item["latin"]?.string)
                result[georgian] = .init(latin: latin, isEjective: item["ejective"]?.bool ?? false)
            }
            return result
        }
        #expect(try entries("letters") == KartuliRomanization.table)
        #expect(try entries("archaic") == KartuliRomanization.archaic)
        #expect(data["ejectiveMarks"]?["apostrophe"]?.string == "'")
        #expect(data["ejectiveMarks"]?["typographicApostrophe"]?.string == "\u{2019}")
    }

    @Test("Default is without apostrophes / ნაგულისხმევი აპოსტროფების გარეშეა")
    func defaultHasNoApostrophes() {
        #expect("წყალტუბო".kartuliRomanized() == "tsqaltubo")
        #expect(KartuliRomanization() == .national)
    }

    @Test("No Georgian letter is left in the output / შედეგში ქართული ასო არ რჩება")
    func noGeorgianLeft() {
        let values: [UInt32] = Array(0x10D0...0x10FA) + [0x10FC, 0x10FD, 0x10FE, 0x10FF]
        let scalars: [Unicode.Scalar] = values.compactMap { Unicode.Scalar($0) }
        let all: String = scalars.map { String($0) }.joined()
        for romanization in [KartuliRomanization.national, .nationalWithApostrophes] {
            #expect(all.kartuliRomanized(romanization).containsGeorgian == false)
            #expect(all.kartuliConverted(to: .mtavruli).kartuliRomanized(romanization).containsGeorgian == false)
            #expect(all.kartuliConverted(to: .asomtavruli).kartuliRomanized(romanization).containsGeorgian == false)
        }
    }
}
