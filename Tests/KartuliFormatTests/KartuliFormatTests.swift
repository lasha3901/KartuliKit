import Testing
import KartuliNumbers
@testable import KartuliFormat

// Rules confirmed by Lasha (2026-11-30): F1-F5. / ლაშას მიერ დადასტურებული წესები.

/// Spaces in the expected strings are no-break spaces in the output. / მოსალოდნელში ჰარი = უწყვეტი ჰარი.
func nbsp(_ text: String) -> String { String(text.map { $0 == " " ? "\u{00A0}" : $0 }) }

@Suite("Prices / ფასები")
struct PriceTests {
    @Test func lari() {
        // F1: point before tetri, space between thousands, ₾ after. / F1.
        #expect(Money(1234, 50, .lari).kartuliFormatted() == nbsp("1 234.50 ₾"))
        #expect(Money(1_234_567, 5, .lari).kartuliFormatted() == nbsp("1 234 567.05 ₾"))
        #expect(Money(999, 99, .lari).kartuliFormatted() == nbsp("999.99 ₾"))
        #expect(Money(minorUnits: 30, currency: .lari).kartuliFormatted() == nbsp("0.30 ₾"))
        #expect(Money(minorUnits: -550, currency: .lari).kartuliFormatted() == nbsp("-5.50 ₾"))
    }

    @Test func wholeAmounts() {
        // F2: „5 ₾“ by default, „5.00 ₾“ as an option. / F2.
        #expect(Money(5, 0, .lari).kartuliFormatted() == nbsp("5 ₾"))
        #expect(Money(5, 0, .lari).kartuliFormatted(alwaysShowsMinor: true) == nbsp("5.00 ₾"))
        #expect(Money(1000, 0, .lari).kartuliFormatted() == nbsp("1 000 ₾"))
    }

    @Test func otherCurrencies() {
        // F2: the sign after the number, like lari. / F2: ნიშანი ბოლოში, როგორც ლარი.
        #expect(Money(5, 0, .dollar).kartuliFormatted() == nbsp("5 $"))
        #expect(Money(12, 99, .euro).kartuliFormatted() == nbsp("12.99 €"))
    }

    @Test func grouping() {
        #expect(kartuliGrouped(0) == "0")
        #expect(kartuliGrouped(999) == "999")
        #expect(kartuliGrouped(1000) == nbsp("1 000"))
        #expect(kartuliGrouped(-1_234_567) == nbsp("-1 234 567"))
    }
}

@Suite("Phone numbers / ტელეფონის ნომრები")
struct PhoneTests {
    @Test func mobile() {
        // F3: „+995 555 12 34 56“, local „555 12 34 56“, no dashes. / F3.
        let number = KartuliPhoneNumber("555123456")
        #expect(number?.kind == .mobile)
        #expect(number?.formatted() == "+995 555 12 34 56")
        #expect(number?.formatted(.local) == "555 12 34 56")
        #expect(number?.e164 == "+995555123456")
        #expect(number?.areaCode == nil)
    }

    @Test func landline() {
        // F4: Tbilisi „+995 32 2 12 34 56“ / „032 2 12 34 56“; regions „+995 422 27 12 34“ / „0422 27 12 34“.
        let tbilisi = KartuliPhoneNumber("0322123456")
        #expect(tbilisi?.kind == .landline)
        #expect(tbilisi?.areaCode == "32")
        #expect(tbilisi?.formatted() == "+995 32 2 12 34 56")
        #expect(tbilisi?.formatted(.local) == "032 2 12 34 56")
        let batumi = KartuliPhoneNumber("422 27 12 34")
        #expect(batumi?.areaCode == "422")
        #expect(batumi?.formatted() == "+995 422 27 12 34")
        #expect(batumi?.formatted(.local) == "0422 27 12 34")
    }

    @Test func acceptedInput() {
        // F5: all of these are the same number; dashes are accepted on input. / F5.
        for text in ["555123456", "555 12 34 56", "+995555123456", "+995 555 12 34 56", "995555123456",
                     "00995 555 12 34 56", "(555) 12-34-56", "555.12.34.56", "+995-555-12-34-56",
                     "555\u{00A0}12\u{00A0}34\u{00A0}56"] {
            #expect(KartuliPhoneNumber(text)?.nationalNumber == "555123456", "\(text)")
        }
        #expect(KartuliPhoneNumber("322123456")?.nationalNumber == "322123456")
        #expect(KartuliPhoneNumber("+995 32 2 12 34 56")?.nationalNumber == "322123456")
    }

    @Test func outputNeverHasDashes() {
        let number = KartuliPhoneNumber("555-12-34-56")!
        #expect(!number.formatted().contains("-"))
        #expect(!number.formatted(.local).contains("-"))
    }

    @Test func rejectedInput() {
        for text in ["", "55512345", "5551234567", "555 12 34 5a", "+1 555 123 4567", "+995 755 12 34 56",
                     "1234567890", "+995 555 12 34 5", "55+5123456", "+00995555123456"] {
            #expect(KartuliPhoneNumber(text) == nil, "\(text)")
        }
    }
}
