// Tests for keyboard layout fixes.
// ტესტები: კლავიატურის განლაგების გასწორება.

import Testing
import KartuliCore
@testable import KartuliTranslit

@Suite("Keyboard layout / კლავიატურის განლაგება")
struct KeyboardLayoutTests {
    @Test("Latin layout → Georgian / ლათინური განლაგება → ქართული",
          arguments: [
              ("gamarjoba", "გამარჯობა"),
              ("Tbilisi", "თბილისი"),
              ("saqarTvelo", "საქართველო"),
              ("Cemi", "ჩემი"),
              ("Wiqa", "ჭიქა"),
              ("wyali", "წყალი"),
              ("Rvino", "ღვინო"),
              ("Jangi", "ჟანგი"),
              ("Zma", "ძმა"),
              ("Sen", "შენ"),
              ("xelSekruleba", "ხელშეკრულება"),
          ])
    func latinToGeorgian(typed: String, meant: String) {
        #expect(typed.convertingKeyboardLayout(.latinToGeorgian) == meant)
    }

    @Test("Georgian layout → Latin / ქართული განლაგება → ლათინური",
          arguments: [
              ("ჰელლო", "hello"),
              ("ცარ", "car"),
              ("თბილისი", "Tbilisi"),
          ])
    func georgianToLatin(typed: String, meant: String) {
        #expect(typed.convertingKeyboardLayout(.georgianToLatin) == meant)
    }

    @Test("Digits, spaces and punctuation are kept / ციფრები, ჰარი და პუნქტუაცია რჩება")
    func passthrough() {
        #expect("gamarjoba, 2026!".convertingKeyboardLayout(.latinToGeorgian) == "გამარჯობა, 2026!")
    }

    @Test("Round trip for every key / ორმხრივი გადაყვანა ყველა კლავიშისთვის")
    func roundTrip() {
        let keys = "abcdefghijklmnopqrstuvwxyzWRTSJZC"
        let georgian = keys.convertingKeyboardLayout(.latinToGeorgian)
        #expect(georgian.kartuliScripts == [.mkhedruli])
        #expect(Set(georgian).count == 33)  // all 33 modern letters / ანბანის 33 ასო
        #expect(georgian.convertingKeyboardLayout(.georgianToLatin) == keys)
    }
}
