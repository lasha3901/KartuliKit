// Tests for keyboard layout fixes.
// ტესტები: კლავიატურის განლაგების გასწორება.
//
// Examples live in `rules/tests/translit/convert-keyboard-layout.json`, shared with the other language ports.
// მაგალითები `rules/tests/translit/convert-keyboard-layout.json`-შია, საერთო სხვა ენების ვერსიებთან.

import Testing
import KartuliCore
import KartuliTestSupport
@testable import KartuliTranslit

@Suite("Keyboard layout / კლავიატურის განლაგება")
struct KeyboardLayoutTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("translit/convert-keyboard-layout"))
    func shared(_ example: SharedCase) throws {
        let direction = try #require(example.options["direction"]?.string)
        let conversion: KartuliLayoutConversion = direction == "georgianToLatin" ? .georgianToLatin : .latinToGeorgian
        let input = try #require(example.input.string)
        #expect(input.kartuliKeyboardLayoutFixed(conversion) == example.expected.string)
    }

    @Test("Swift table = shared JSON table / Swift-ის ცხრილი = საერთო JSON ცხრილი")
    func tableMatchesSharedData() throws {
        let data = SharedRules.json("data/translit/keyboard-georgian-qwerty")
        func table(_ key: String) throws -> [Character: Character] {
            var result: [Character: Character] = [:]
            for (key, letter) in try #require(data[key]?.object) {
                result[try #require(key.first)] = try #require(letter.string?.first)
            }
            return result
        }
        #expect(try table("unshifted") == KeyboardLayout.unshifted)
        #expect(try table("shifted") == KeyboardLayout.shifted)
    }

    @Test("Round trip for every key / ორმხრივი გადაყვანა ყველა კლავიშისთვის")
    func roundTrip() {
        let keys = "abcdefghijklmnopqrstuvwxyzWRTSJZC"
        let georgian = keys.kartuliKeyboardLayoutFixed(.latinToGeorgian)
        #expect(georgian.kartuliScripts == [.mkhedruli])
        #expect(Set(georgian).count == 33)  // all 33 modern letters / ანბანის 33 ასო
        #expect(georgian.kartuliKeyboardLayoutFixed(.georgianToLatin) == keys)
    }
}
