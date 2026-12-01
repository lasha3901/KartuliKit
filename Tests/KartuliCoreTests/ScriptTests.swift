// Tests for script detection, conversion and normalization.
// ტესტები: დამწერლობის ამოცნობა, გადაყვანა, ნორმალიზაცია.
//
// Examples live in `rules/tests/core/*.json`, ranges in `rules/data/core/scripts.json`,
// shared with the other language ports.
// მაგალითები `rules/tests/core/*.json`-შია, დიაპაზონები `rules/data/core/scripts.json`-ში,
// საერთო სხვა ენების ვერსიებთან.

import Testing
import KartuliTestSupport
@testable import KartuliCore

let scriptIDs: [String: KartuliScript] = [
    "mkhedruli": .mkhedruli, "mtavruli": .mtavruli, "asomtavruli": .asomtavruli, "nuskhuri": .nuskhuri,
    "latin": .latin, "cyrillic": .cyrillic,
]

@Suite("Scripts / დამწერლობები")
struct ScriptTests {
    @Test("Detection / ამოცნობა", arguments: SharedRules.cases("core/scripts"))
    func scripts(_ example: SharedCase) throws {
        let text = try #require(example.input.string)
        if let dominant = example.expected["dominant"] {
            #expect(text.dominantKartuliScript == dominant.string.flatMap { scriptIDs[$0] })
        }
        if let scripts = example.expected["scripts"]?.array {
            #expect(text.kartuliScripts == Set(scripts.compactMap { $0.string.flatMap { scriptIDs[$0] } }))
        }
    }

    @Test("containsGeorgian", arguments: SharedRules.cases("core/contains-georgian"))
    func containsGeorgian(_ example: SharedCase) throws {
        #expect(try #require(example.input.string).containsGeorgian == example.expected.bool)
    }

    @Test("Mixed-script words / შერეული სიტყვები", arguments: SharedRules.cases("core/mixed-script-words"))
    func kartuliMixedScriptWords(_ example: SharedCase) throws {
        let words = try #require(example.input.string).kartuliMixedScriptWords.map(String.init)
        #expect(words == example.expected.array?.compactMap(\.string))
    }

    @Test("Digits and punctuation have no script / ციფრებს და პუნქტუაციას დამწერლობა არ აქვს")
    func nonLetters() {
        for character in "0123456789 .,;:!?-–„“\u{10FB}" {
            #expect(character.kartuliScript == nil, "\(character)")
        }
    }

    @Test("Swift ranges = shared JSON / Swift-ის დიაპაზონები = საერთო JSON")
    func rangesMatchSharedData() throws {
        let data = SharedRules.json("data/core/scripts")
        for (name, ranges) in try #require(data["scripts"]?.object) {
            let script = try #require(scriptIDs[name])
            for range in try #require(ranges.array) {
                let bounds = try #require(range.array).compactMap { $0.string.flatMap { UInt32($0, radix: 16) } }
                try #require(bounds.count == 2)
                for value in bounds[0]...bounds[1] {
                    guard let scalar = Unicode.Scalar(value) else { continue }
                    // Latin and Cyrillic count only letters. / ლათინური და კირილიცა მხოლოდ ასოებს ითვლის.
                    if script == .latin || script == .cyrillic, !scalar.properties.isAlphabetic { continue }
                    #expect(scalar.kartuliScript == script, "U+\(String(value, radix: 16, uppercase: true))")
                }
            }
        }
        let invisibles = try #require(data["invisibles"]?.array).compactMap { $0.string.flatMap { UInt32($0, radix: 16) } }
        #expect(Set(invisibles) == String.invisibles)
    }
}

@Suite("Script conversion / დამწერლობის გადაყვანა")
struct ScriptConversionTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("core/convert-script"))
    func convert(_ example: SharedCase) throws {
        let text = try #require(example.input.string)
        let result: String? = switch example.options["conversion"]?.string {
        case "mtavruliToMkhedruli": text.mtavruliToMkhedruli()
        case "mkhedruliToMtavruli": text.mkhedruliToMtavruli()
        case "mkhedruliToAsomtavruli": text.mkhedruliToAsomtavruli()
        case "toMkhedruli": text.toMkhedruli()
        default: nil
        }
        #expect(result == example.expected.string)
    }

    @Test("Mtavruli ↔ Mkhedruli round trip for all letters / მთავრული ↔ მხედრული ყველა ასოსთვის")
    func roundTrip() {
        let mkhedruli = (0x10D0...0x10FA).compactMap(Unicode.Scalar.init).map(String.init).joined()
            + "ჽჾჿ"
        let mtavruli = mkhedruli.mkhedruliToMtavruli()
        #expect(mtavruli.kartuliScripts == [.mtavruli])
        #expect(mtavruli.mtavruliToMkhedruli() == mkhedruli)
        // Must match Unicode's own case mapping. / უნდა ემთხვეოდეს Unicode-ის რეგისტრს.
        #expect(mtavruli == mkhedruli.uppercased())
        #expect("ქართველი".mkhedruliToAsomtavruli().toMkhedruli() == "ქართველი")
    }
}

@Suite("Normalization / ნორმალიზაცია")
struct NormalizationTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("core/normalize"))
    func normalize(_ example: SharedCase) throws {
        let text = try #require(example.input.string)
        let ids: [String: KartuliNormalizationOptions] = [
            "mtavruliToMkhedruli": .mtavruliToMkhedruli, "khutsuriToMkhedruli": .khutsuriToMkhedruli,
            "removeInvisibles": .removeInvisibles, "collapseWhitespace": .collapseWhitespace,
        ]
        let options: KartuliNormalizationOptions = if let list = example.options["options"]?.array {
            KartuliNormalizationOptions(list.compactMap { $0.string.flatMap { ids[$0] } })
        } else {
            .default
        }
        #expect(text.kartuliNormalized(options) == example.expected.string)
    }
}
