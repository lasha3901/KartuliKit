// Tests for the National System (2002) romanization.
// ტესტები: ეროვნული სისტემის (2002) რომანიზაცია.

import Testing
@testable import KartuliTranslit

@Suite("National romanization (2002) / ეროვნული რომანიზაცია (2002)")
struct RomanizationTests {
    @Test("Full alphabet table / სრული ანბანი")
    func alphabet() {
        let georgian = "აბგდევზთიკლმნოპჟრსტუფქღყშჩცძწჭხჯჰ"
        let expected = "abgdevztik'lmnop'zhrst'upkghq'shchtsdzts'ch'khjh"
        #expect(georgian.romanized() == expected)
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
              ("წყალტუბო", "ts'q'alt'ubo"),
              ("ჭიათურა", "ch'iatura"),
              ("ღვინო", "ghvino"),
              ("ჟინვალი", "zhinvali"),
          ])
    func placeNames(georgian: String, latin: String) {
        #expect(georgian.romanized() == latin)
    }

    @Test("Without apostrophes / აპოსტროფების გარეშე",
          arguments: [
              ("წყალტუბო", "tsqaltubo"),
              ("ჭიათურა", "chiatura"),
              ("კახეთი", "kakheti"),
              ("გურჯაანი", "gurjaani"),
          ])
    func withoutApostrophes(georgian: String, latin: String) {
        #expect(georgian.romanized(.nationalWithoutApostrophes) == latin)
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

    @Test("Non-Georgian text and archaic letters are kept / არაქართული ტექსტი და არქაული ასოები რჩება")
    func passthrough() {
        #expect("iPhone 17 - ₾ 3 499".romanized() == "iPhone 17 - ₾ 3 499")
        #expect("„თბილისი“, 2026".romanized() == "„tbilisi“, 2026")
        #expect("ჱ ჲ ჳ ჴ ჵ".romanized() == "ჱ ჲ ჳ ჴ ჵ")
    }
}
