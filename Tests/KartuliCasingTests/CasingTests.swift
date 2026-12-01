// Tests for Georgian-aware casing.
// ტესტები: რეგისტრი ქართულის გათვალისწინებით.
//
// Examples live in `rules/tests/casing/*.json`, shared with the other language ports.
// მაგალითები `rules/tests/casing/*.json`-შია, საერთო სხვა ენების ვერსიებთან.

import Testing
import KartuliTestSupport
@testable import KartuliCasing

@Suite("Casing / რეგისტრი")
struct CasingTests {
    @Test("Uppercase / uppercase", arguments: SharedRules.cases("casing/uppercase"))
    func uppercase(_ example: SharedCase) throws {
        let text = try #require(example.input.string)
        let georgian: GeorgianUppercasing = example.options["georgian"]?.string == "preserve" ? .preserve : .mtavruli
        #expect(text.kartuliUppercased(georgian: georgian) == example.expected.string)
        if georgian == .mtavruli {
            // The default is the same as the standard library. / ნაგულისხმევი სტანდარტული ბიბლიოთეკის იგივეა.
            #expect(text.kartuliUppercased() == text.uppercased())
        }
    }

    @Test("Lowercase / lowercase", arguments: SharedRules.cases("casing/lowercase"))
    func lowercase(_ example: SharedCase) throws {
        #expect(try #require(example.input.string).kartuliLowercased() == example.expected.string)
    }

    @Test("containsMtavruli", arguments: SharedRules.cases("casing/contains-mtavruli"))
    func containsMtavruli(_ example: SharedCase) throws {
        #expect(try #require(example.input.string).containsMtavruli == example.expected.bool)
    }

    @Test("Substrings work too / Substring-ებიც მუშაობს")
    func substring() {
        let text = "ღილაკი: button"
        let tail = text[text.firstIndex(of: "b")!...]
        #expect(tail.kartuliUppercased(georgian: .preserve) == "BUTTON")
        #expect(text.dropLast(8).kartuliUppercased() == "ᲦᲘᲚᲐᲙᲘ")
    }
}
