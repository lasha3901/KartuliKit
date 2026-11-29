// Tests for Georgian-aware casing.
// ტესტები: რეგისტრი ქართულის გათვალისწინებით.

import Testing
@testable import KartuliCasing

@Suite("Uppercasing / uppercase")
struct UppercasingTests {
    @Test("Standard library turns Georgian into Mtavruli / სტანდარტული ბიბლიოთეკა ქართულს მთავრულად აქცევს")
    func standardLibraryBehavior() {
        // This is the problem KartuliCasing solves. / ეს არის პრობლემა, რომელსაც KartuliCasing აგვარებს.
        #expect("შენახვა".uppercased() == "ᲨᲔᲜᲐᲮᲕᲐ")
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
        #expect(input.kartuliUppercased() == expected)
        #expect(input.kartuliUppercased(georgian: .preserve) == expected)
    }

    @Test("Mtavruli mode matches uppercased() / mtavruli რეჟიმი უდრის uppercased()-ს")
    func mtavruliMode() {
        #expect("Tbilisi თბილისი".kartuliUppercased(georgian: .mtavruli) == "TBILISI ᲗᲑᲘᲚᲘᲡᲘ")
    }

    @Test("Existing Mtavruli stays Mtavruli / არსებული მთავრული მთავრულად რჩება")
    func existingMtavruli() {
        #expect("ᲡᲐᲥᲐᲠᲗᲕᲔᲚᲝ".kartuliUppercased() == "ᲡᲐᲥᲐᲠᲗᲕᲔᲚᲝ")
    }

    @Test("Substrings work too / Substring-ებიც მუშაობს")
    func substring() {
        let text = "ღილაკი: button"
        let tail = text[text.firstIndex(of: "b")!...]
        #expect(tail.kartuliUppercased() == "BUTTON")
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
