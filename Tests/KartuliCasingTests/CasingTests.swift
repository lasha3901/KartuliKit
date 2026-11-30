// Tests for Georgian-aware casing.
// ტესტები: რეგისტრი ქართულის გათვალისწინებით.

import Testing
@testable import KartuliCasing

@Suite("Uppercasing / uppercase")
struct UppercasingTests {
    @Test("Standard library turns Georgian into Mtavruli / სტანდარტული ბიბლიოთეკა ქართულს მთავრულად აქცევს")
    func standardLibraryBehavior() {
        // Unicode 11+ behavior; the KartuliCasing default matches it, `.preserve` is the alternative.
        // Unicode 11+-ის ქცევა; KartuliCasing-ის ნაგულისხმევი მას ემთხვევა, `.preserve` - ალტერნატივაა.
        #expect("შენახვა".uppercased() == "ᲨᲔᲜᲐᲮᲕᲐ")
    }

    @Test("Khutsuri: Nuskhuri ↔ Asomtavruli is a Unicode case pair / ხუცური: ნუსხური ↔ ასომთავრული რეგისტრის წყვილია")
    func khutsuri() {
        // Unicode: Asomtavruli U+10A0-10CD (uppercase), Nuskhuri U+2D00-2D2D (lowercase).
        #expect("ⴕⴀⴐⴇⴅⴄⴊⴈ".kartuliUppercased() == "ႵႠႰႧႥႤႪႨ")
        #expect("ⴕⴀⴐⴇⴅⴄⴊⴈ".kartuliUppercased(georgian: .preserve) == "ႵႠႰႧႥႤႪႨ")
        #expect("ႵႠႰႧႥႤႪႨ".kartuliLowercased() == "ⴕⴀⴐⴇⴅⴄⴊⴈ")
    }

    @Test("Preserve keeps Mkhedruli, uppercases Latin / preserve მხედრულს იცავს, ლათინურს ადიდებს",
          arguments: [
              ("შენახვა", "შენახვა"),
              ("Save", "SAVE"),
              ("Tbilisi თბილისი", "TBILISI თბილისი"),
              ("iPhone-ის ეკრანი", "IPHONE-ის ეკრანი"),
              ("Right of Way: საგზაო ნიშნები", "RIGHT OF WAY: საგზაო ნიშნები"),
              ("straße და ქუჩა", "STRASSE და ქუჩა"),
              ("", ""),
          ])
    func preserve(input: String, expected: String) {
        #expect(input.kartuliUppercased(georgian: .preserve) == expected)
    }

    @Test("Default: when Latin is uppercased, Georgian becomes Mtavruli / ნაგულისხმევი: ლათინურთან ერთად ქართულიც მთავრულდება",
          arguments: [
              ("Save შენახვა", "SAVE ᲨᲔᲜᲐᲮᲕᲐ"),
              ("Tbilisi თბილისი", "TBILISI ᲗᲑᲘᲚᲘᲡᲘ"),
              ("საგზაო ნიშნები", "ᲡᲐᲒᲖᲐᲝ ᲜᲘᲨᲜᲔᲑᲘ"),
          ])
    func defaultIsMtavruli(input: String, expected: String) {
        #expect(input.kartuliUppercased() == expected)
        #expect(input.kartuliUppercased(georgian: .mtavruli) == expected)
        #expect(input.kartuliUppercased() == input.uppercased())
    }

    @Test("Existing Mtavruli stays Mtavruli / არსებული მთავრული მთავრულად რჩება")
    func existingMtavruli() {
        #expect("ᲡᲐᲥᲐᲠᲗᲕᲔᲚᲝ".kartuliUppercased() == "ᲡᲐᲥᲐᲠᲗᲕᲔᲚᲝ")
        #expect("ᲡᲐᲥᲐᲠᲗᲕᲔᲚᲝ".kartuliUppercased(georgian: .preserve) == "ᲡᲐᲥᲐᲠᲗᲕᲔᲚᲝ")
    }

    @Test("Substrings work too / Substring-ებიც მუშაობს")
    func substring() {
        let text = "ღილაკი: button"
        let tail = text[text.firstIndex(of: "b")!...]
        #expect(tail.kartuliUppercased(georgian: .preserve) == "BUTTON")
        #expect(text.dropLast(8).kartuliUppercased() == "ᲦᲘᲚᲐᲙᲘ")
    }
}

@Suite("Lowercasing and detection / lowercase და ამოცნობა")
struct LowercasingTests {
    @Test("Mtavruli → Mkhedruli when lowercasing / lowercase-ისას მთავრული → მხედრული")
    func lowercase() {
        #expect("ᲡᲐᲥᲐᲠᲗᲕᲔᲚᲝ GEORGIA".kartuliLowercased() == "საქართველო georgia")
    }

    @Test("containsMtavruli")
    func containsMtavruli() {
        #expect("ᲗᲑᲘᲚᲘᲡᲘ".containsMtavruli)
        #expect("თბილისი".containsMtavruli == false)
        #expect("TBILISI".containsMtavruli == false)
    }
}
