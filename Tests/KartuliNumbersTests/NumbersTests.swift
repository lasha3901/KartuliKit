// Tests for Georgian numbers. Every example was confirmed by a native speaker.
// ტესტები ქართული რიცხვებისთვის. ყველა მაგალითი დაადასტურა ქართულენოვანმა.

import Testing
@testable import KartuliNumbers

@Suite("Cardinal words / რაოდენობითი რიცხვები")
struct CardinalTests {
    @Test("0-19", arguments: [
        (0, "ნული"), (1, "ერთი"), (2, "ორი"), (3, "სამი"), (4, "ოთხი"), (5, "ხუთი"), (6, "ექვსი"),
        (7, "შვიდი"), (8, "რვა"), (9, "ცხრა"), (10, "ათი"), (11, "თერთმეტი"), (12, "თორმეტი"),
        (13, "ცამეტი"), (14, "თოთხმეტი"), (15, "თხუთმეტი"), (16, "თექვსმეტი"), (17, "ჩვიდმეტი"),
        (18, "თვრამეტი"), (19, "ცხრამეტი"),
    ])
    func basic(n: Int, words: String) {
        #expect(n.kartuliWords == words)
    }

    @Test("Vigesimal 20-99 / ოცობითი 20-99", arguments: [
        (20, "ოცი"), (21, "ოცდაერთი"), (30, "ოცდაათი"), (35, "ოცდათხუთმეტი"), (40, "ორმოცი"),
        (55, "ორმოცდათხუთმეტი"), (60, "სამოცი"), (77, "სამოცდაჩვიდმეტი"), (80, "ოთხმოცი"),
        (85, "ოთხმოცდახუთი"), (99, "ოთხმოცდაცხრამეტი"),
    ])
    func vigesimal(n: Int, words: String) {
        #expect(n.kartuliWords == words)
    }

    @Test("Hundreds / ასეულები", arguments: [
        (100, "ასი"), (101, "ას ერთი"), (200, "ორასი"), (250, "ორას ორმოცდაათი"), (800, "რვაასი"),
        (900, "ცხრაასი"), (999, "ცხრაას ოთხმოცდაცხრამეტი"),
    ])
    func hundreds(n: Int, words: String) {
        #expect(n.kartuliWords == words)
    }

    @Test("Thousands and more / ათასეულები და მეტი", arguments: [
        (1000, "ათასი"), (1001, "ათას ერთი"), (1985, "ათას ცხრაას ოთხმოცდახუთი"),
        (2000, "ორი ათასი"), (2026, "ორი ათას ოცდაექვსი"), (21_000, "ოცდაერთი ათასი"),
        (500_000, "ხუთასი ათასი"), (1_000_000, "მილიონი"), (2_500_000, "ორი მილიონ ხუთასი ათასი"),
        (1_000_000_000, "მილიარდი"), (1_000_000_000_000, "ტრილიონი"), (2_000_000_000_000, "ორი ტრილიონი"),
        (3_000_000_000_001, "სამი ტრილიონ ერთი"),
    ])
    func large(n: Int, words: String) {
        #expect(n.kartuliWords == words)
    }

    @Test("Negative and out of range / უარყოფითი და დიაპაზონს გარეთ")
    func edges() {
        #expect((-5).kartuliWords == "მინუს ხუთი")
        #expect(999_999_999_999_999.kartuliWords != nil)
        #expect(1_000_000_000_000_000.kartuliWords == nil)
        #expect(UInt8(21).kartuliWords == "ოცდაერთი")
    }
}

@Suite("Ordinals / რიგობითი რიცხვები")
struct OrdinalTests {
    @Test("Words / სიტყვებით", arguments: [
        (1, "პირველი"), (2, "მეორე"), (3, "მესამე"), (8, "მერვე"), (9, "მეცხრე"), (10, "მეათე"),
        (11, "მეთერთმეტე"), (19, "მეცხრამეტე"), (20, "მეოცე"), (21, "ოცდამეერთე"), (22, "ოცდამეორე"),
        (40, "მეორმოცე"), (85, "ოთხმოცდამეხუთე"), (100, "მეასე"), (101, "ას პირველი"),
        (121, "ას ოცდამეერთე"), (200, "მეორასე"), (1000, "მეათასე"), (1001, "ათას პირველი"),
        (1985, "ათას ცხრაას ოთხმოცდამეხუთე"), (2000, "მეორიათასე"), (3000, "მესამიათასე"),
        (21_000, "მეოცდაერთიათასე"), (1_000_000, "მემილიონე"), (2_000_000, "მეორიმილიონე"),
        (1_000_000_000_000, "მეტრილიონე"),
    ])
    func words(n: Int, words: String) {
        #expect(n.kartuliOrdinalWords == words)
    }

    @Test("Short form / მოკლე ფორმა", arguments: [
        (1, "1-ლი"), (2, "მე-2"), (5, "მე-5"), (20, "მე-20"), (21, "21-ე"), (85, "85-ე"), (100, "მე-100"),
        (101, "101-ე"),
    ])
    func short(n: Int, short: String) {
        #expect(n.kartuliOrdinalShort == short)
    }

    @Test("No ordinal for zero or negative / ნულს და უარყოფითს რიგობითი არ აქვს")
    func invalid() {
        #expect(0.kartuliOrdinalWords == nil)
        #expect((-1).kartuliOrdinalShort == nil)
    }
}

@Suite("Money / ფული")
struct MoneyTests {
    @Test("Lari and tetri / ლარი და თეთრი")
    func lari() {
        #expect(Money(5, 30, .lari).kartuliWords() == "ხუთი ლარი და ოცდაათი თეთრი")
        #expect(Money(minorUnits: 530, currency: .lari) == Money(5, 30, .lari))
        #expect(Money(1, 1, .lari).kartuliWords() == "ერთი ლარი და ერთი თეთრი")
    }

    @Test("Zero tetri is omitted unless asked / ნული თეთრი გამოტოვებულია, თუ არ მოითხოვე")
    func zeroMinor() {
        #expect(Money(5, 0, .lari).kartuliWords() == "ხუთი ლარი")
        #expect(Money(5, 0, .lari).kartuliWords(includeZeroMinor: true) == "ხუთი ლარი და ნული თეთრი")
    }

    @Test("Zero lari is omitted unless asked / ნული ლარი გამოტოვებულია, თუ არ მოითხოვე")
    func zeroMajor() {
        #expect(Money(0, 30, .lari).kartuliWords() == "ოცდაათი თეთრი")
        #expect(Money(0, 30, .lari).kartuliWords(includeZeroMajor: true) == "ნული ლარი და ოცდაათი თეთრი")
        #expect(Money(0, 0, .lari).kartuliWords() == "ნული ლარი")
        #expect(Money(0, 0, .lari).kartuliWords(includeZeroMajor: true, includeZeroMinor: true)
            == "ნული ლარი და ნული თეთრი")
        #expect(Money(minorUnits: -30, currency: .lari).kartuliWords() == "მინუს ოცდაათი თეთრი")
    }

    @Test("Dollar and euro / დოლარი და ევრო")
    func otherCurrencies() {
        #expect(Money(12, 99, .dollar).kartuliWords() == "თორმეტი დოლარი და ოთხმოცდაცხრამეტი ცენტი")
        #expect(Money(100, 0, .euro).kartuliWords() == "ასი ევრო")
    }
}

@Suite("Alphabetic numerals / ანბანური რიცხვები")
struct AlphabeticNumeralTests {
    @Test("Mkhedruli / მხედრული", arguments: [
        (1, "ა"), (8, "ჱ"), (9, "თ"), (10, "ი"), (11, "ია"), (60, "ჲ"), (90, "ჟ"), (100, "რ"),
        (400, "ჳ"), (900, "შ"), (1000, "ჩ"), (2026, "ცკვ"), (7000, "ჴ"), (9999, "ჰშჟთ"), (10_000, "ჵ"),
    ])
    func mkhedruli(n: Int, numeral: String) {
        #expect(n.georgianAlphabeticNumeral() == numeral)
    }

    @Test("Asomtavruli / ასომთავრული")
    func asomtavruli() {
        #expect(2026.georgianAlphabeticNumeral(.asomtavruli) == "ႺႩႥ")
        #expect(10_000.georgianAlphabeticNumeral(.asomtavruli) == "Ⴥ")
    }

    @Test("Out of range / დიაპაზონს გარეთ")
    func range() {
        #expect(0.georgianAlphabeticNumeral() == nil)
        #expect(10_001.georgianAlphabeticNumeral() == nil)
    }
}
