// Tests for script detection, conversion and normalization.
// ტესტები: დამწერლობის ამოცნობა, გადაყვანა, ნორმალიზაცია.

import Testing
@testable import KartuliCore

@Suite("Script detection / დამწერლობის ამოცნობა")
struct ScriptDetectionTests {
    @Test("Each Georgian script is recognized / ყველა ქართული დამწერლობა ამოიცნობა",
          arguments: [
              ("ქართული", Script.mkhedruli),
              ("ᲥᲐᲠᲗᲣᲚᲘ", .mtavruli),
              ("ႵႠႰႧႳႪႨ", .asomtavruli),
              ("ⴕⴀⴐⴇⴓⴊⴈ", .nuskhuri),
              ("Kartuli", .latin),
              ("Картули", .cyrillic),
          ])
    func dominantScript(text: String, expected: Script) {
        #expect(text.dominantKartuliScript == expected)
        #expect(text.kartuliScripts == [expected])
    }

    @Test("Digits and punctuation have no script / ციფრებს და პუნქტუაციას დამწერლობა არ აქვს")
    func nonLetters() {
        for character in "0123456789 .,;:!?-–„“\u{10FB}" {
            #expect(character.kartuliScript == nil, "\(character)")
        }
        #expect("2026, ₾ 15".dominantKartuliScript == nil)
    }

    @Test("Mixed strings / შერეული სტრიქონები")
    func mixed() {
        #expect("Hello გამარჯობა".kartuliScripts == [.latin, .mkhedruli])
        #expect("Right of Way - საგზაო წესები".dominantKartuliScript == .mkhedruli)
        #expect("iPhone 17".containsGeorgian == false)
        #expect("iPhone-ის ეკრანი".containsGeorgian)
    }

    @Test("Mixed-script words: Latin look-alikes in Georgian words / შერეული სიტყვები")
    func mixedScriptWords() {
        // Latin "a" inside "ქუთაისი". / ლათინური "a" სიტყვაში „ქუთაისი“.
        #expect("თბილისი და ქუთaისი".mixedScriptWords == ["ქუთaისი"])
        // Brand + Georgian suffix with a hyphen is also reported: the caller decides.
        // ბრენდი + ქართული სუფიქსი დეფისით ასევე ჩანს: გადაწყვეტს გამომძახებელი.
        #expect("iPhone-ის".mixedScriptWords == ["iPhone-ის"])
        #expect("Apple და Google".mixedScriptWords.isEmpty)
    }
}

@Suite("Script conversion / დამწერლობის გადაყვანა")
struct ScriptConversionTests {
    @Test("Mtavruli ↔ Mkhedruli round trip for all letters / მთავრული ↔ მხედრული ყველა ასოსთვის")
    func roundTrip() {
        let mkhedruli = (0x10D0...0x10FA).compactMap(Unicode.Scalar.init).map(String.init).joined()
            + "ჽჾჿ"
        let mtavruli = mkhedruli.mkhedruliToMtavruli()
        #expect(mtavruli.kartuliScripts == [.mtavruli])
        #expect(mtavruli.mtavruliToMkhedruli() == mkhedruli)
        // Must match Unicode's own case mapping. / უნდა ემთხვეოდეს Unicode-ის რეგისტრს.
        #expect(mtavruli == mkhedruli.uppercased())
    }

    @Test("Real words / რეალური სიტყვები")
    func words() {
        #expect("ᲗᲑᲘᲚᲘᲡᲘ".mtavruliToMkhedruli() == "თბილისი")
        #expect("საქართველო".mkhedruliToMtavruli() == "ᲡᲐᲥᲐᲠᲗᲕᲔᲚᲝ")
        #expect("ᲗᲑᲘᲚᲘᲡᲘ Tbilisi".mtavruliToMkhedruli() == "თბილისი Tbilisi")
    }

    @Test("Khutsuri → Mkhedruli / ხუცური → მხედრული")
    func khutsuri() {
        #expect("ႵႠႰႧႥႤႪႨ".toMkhedruli() == "ქართველი")
        #expect("ⴕⴀⴐⴇⴅⴄⴊⴈ".toMkhedruli() == "ქართველი")
        #expect("ქართველი".mkhedruliToAsomtavruli() == "ႵႠႰႧႥႤႪႨ")
        #expect("ქართველი".mkhedruliToAsomtavruli().toMkhedruli() == "ქართველი")
    }

    @Test("Letters without a Mtavruli form stay / ასოები მთავრულის გარეშე რჩება")
    func noMtavruliForm() {
        // U+10FC MODIFIER LETTER GEORGIAN NAR, U+10FB paragraph separator.
        #expect("\u{10FC}\u{10FB}".mkhedruliToMtavruli() == "\u{10FC}\u{10FB}")
    }
}

@Suite("Normalization / ნორმალიზაცია")
struct NormalizationTests {
    @Test("Default: Mtavruli and invisibles / ნაგულისხმევი: მთავრული და უხილავი სიმბოლოები")
    func defaults() {
        #expect("ᲗᲑᲘᲚᲘ\u{200B}ᲡᲘ".kartuliNormalized() == "თბილისი")
        #expect("\u{FEFF}გამარ\u{00AD}ჯობა".kartuliNormalized() == "გამარჯობა")
        // Khutsuri is kept by default. / ხუცური ნაგულისხმევად რჩება.
        #expect("ႵႠႰႧႥႤႪႨ".kartuliNormalized() == "ႵႠႰႧႥႤႪႨ")
    }

    @Test("Whitespace and Khutsuri options / ჰარისა და ხუცურის პარამეტრები")
    func options() {
        #expect("  საგზაო \n\t შემთხვევა  ".kartuliNormalized(.collapseWhitespace) == "საგზაო შემთხვევა")
        #expect("ႵႠႰႧႥႤႪႨ".kartuliNormalized(.khutsuriToMkhedruli) == "ქართველი")
        #expect("ᲗᲑᲘᲚᲘᲡᲘ".kartuliNormalized([]) == "ᲗᲑᲘᲚᲘᲡᲘ")
    }
}
