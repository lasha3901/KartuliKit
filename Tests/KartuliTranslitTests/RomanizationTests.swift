// Tests for the National System (2002) romanization.
// ტესტები: ეროვნული სისტემის (2002) რომანიზაცია.

import Testing
import KartuliCore
@testable import KartuliTranslit

@Suite("National romanization (2002) / ეროვნული რომანიზაცია (2002)")
struct RomanizationTests {
    @Test("Full alphabet table / სრული ანბანი")
    func alphabet() {
        let georgian = "აბგდევზთიკლმნოპჟრსტუფქღყშჩცძწჭხჯჰ"
        #expect(georgian.romanized() == "abgdevztiklmnopzhrstupkghqshchtsdztschkhjh")
        #expect(georgian.romanized(.nationalWithApostrophes)
            == "abgdevztik'lmnop'zhrst'upkghq'shchtsdzts'ch'khjh")
    }

    @Test("Default is without apostrophes / ნაგულისხმევი აპოსტროფების გარეშეა")
    func defaultHasNoApostrophes() {
        #expect("წყალტუბო".romanized() == "tsqaltubo")
        #expect(Romanization() == .national)
    }

    @Test("Place names / გეოგრაფიული სახელები",
          arguments: [
              ("თბილისი", "tbilisi"),
              ("ქუთაისი", "kutaisi"),
              ("ბათუმი", "batumi"),
              ("რუსთავი", "rustavi"),
              ("ზუგდიდი", "zugdidi"),
              ("მცხეთა", "mtskheta"),
              ("საქართველო", "sakartvelo"),
              ("წყალტუბო", "tsqaltubo"),
              ("ჭიათურა", "chiatura"),
              ("ღვინო", "ghvino"),
              ("ჟინვალი", "zhinvali"),
          ])
    func placeNames(georgian: String, latin: String) {
        #expect(georgian.romanized() == latin)
    }

    @Test("With apostrophes / აპოსტროფებით",
          arguments: [
              ("წყალტუბო", "ts'q'alt'ubo"),
              ("ჭიათურა", "ch'iatura"),
              ("კახეთი", "k'akheti"),
              ("გურჯაანი", "gurjaani"),
          ])
    func withApostrophes(georgian: String, latin: String) {
        #expect(georgian.romanized(.nationalWithApostrophes) == latin)
    }

    @Test("Typographic apostrophe / ტიპოგრაფიული აპოსტროფი")
    func typographic() {
        #expect("კახეთი".romanized(Romanization(ejectiveMark: .typographicApostrophe)) == "k\u{2019}akheti")
    }

    @Test("Mtavruli becomes uppercase Latin / მთავრული ხდება uppercase ლათინური")
    func mtavruli() {
        #expect("ᲗᲑᲘᲚᲘᲡᲘ".romanized() == "TBILISI")
        #expect("ᲨᲝᲗᲐ ᲠᲣᲡᲗᲐᲕᲔᲚᲘ".romanized() == "SHOTA RUSTAVELI")
    }

    @Test("Non-Georgian text is kept / არაქართული ტექსტი რჩება")
    func passthrough() {
        #expect("iPhone 17 - ₾ 3 499".romanized() == "iPhone 17 - ₾ 3 499")
        #expect("„თბილისი“, 2026".romanized() == "„tbilisi“, 2026")
    }

    // ⚠️ Provisional values, to be verified. / ⚠️ წინასწარი მნიშვნელობები, გადასამოწმებელი.
    @Test("Archaic letters follow pronunciation / არქაული ასოები გამოთქმით")
    func archaic() {
        #expect("ჱ ჲ ჳ ჴ ჵ ჶ ჷ ჹ".romanized() == "ey y w q o f e g")
        #expect("ჸ ჺ".romanized() == " ")
    }

    @Test("No Georgian letter is left in the output / შედეგში ქართული ასო არ რჩება")
    func noGeorgianLeft() {
        let values: [UInt32] = Array(0x10D0...0x10FA) + [0x10FC, 0x10FD, 0x10FE, 0x10FF]
        let scalars: [Unicode.Scalar] = values.compactMap { Unicode.Scalar($0) }
        let all: String = scalars.map { String($0) }.joined()
        for romanization in [Romanization.national, .nationalWithApostrophes] {
            #expect(all.romanized(romanization).containsGeorgian == false)
            #expect(all.mkhedruliToMtavruli().romanized(romanization).containsGeorgian == false)
            #expect(all.mkhedruliToAsomtavruli().romanized(romanization).containsGeorgian == false)
        }
    }

    @Test("Khutsuri is read like Mkhedruli / ხუცური მხედრულივით იკითხება")
    func khutsuri() {
        #expect("ႵႠႰႧႥႤႪႨ".romanized() == "kartveli")
    }
}
