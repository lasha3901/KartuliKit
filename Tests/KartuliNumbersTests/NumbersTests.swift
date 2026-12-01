// Tests for Georgian numbers. Every example was confirmed by a native speaker.
// ტესტები ქართული რიცხვებისთვის. ყველა მაგალითი დაადასტურა ქართულენოვანმა.
//
// Examples live in `rules/tests/numbers/*.json`, tables in `rules/data/numbers/*.json`,
// shared with the other language ports.
// მაგალითები `rules/tests/numbers/*.json`-შია, ცხრილები `rules/data/numbers/*.json`-ში,
// საერთო სხვა ენების ვერსიებთან.

import Testing
import KartuliTestSupport
@testable import KartuliNumbers

@Suite("Cardinal words / რაოდენობითი რიცხვები")
struct CardinalTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("numbers/cardinal-words"))
    func shared(_ example: SharedCase) throws {
        let n = try #require(example.input.int)
        #expect(n.kartuliWords == example.expected.string)
    }

    @Test("Swift table = shared JSON table / Swift-ის ცხრილი = საერთო JSON ცხრილი")
    func tableMatchesSharedData() throws {
        let data = SharedRules.json("data/numbers/cardinal")
        #expect(data["basic"]?.array?.compactMap(\.string) == GeorgianNumerals.basic)
        #expect(data["twentiesStems"]?.array?.compactMap(\.string) == GeorgianNumerals.twentiesStems)
        #expect(data["hundredsStems"]?.array?.compactMap(\.string) == GeorgianNumerals.hundredsStems)
        let scales = try #require(data["scales"]?.array)
        #expect(scales.compactMap { $0["value"]?.int } == GeorgianNumerals.scales.map(\.value))
        #expect(scales.compactMap { $0["stem"]?.string } == GeorgianNumerals.scales.map(\.stem))
        #expect(data["maximum"]?.int == kartuliWordsRange.upperBound)
        #expect(data["minus"]?.string == "მინუს")
    }

    @Test("Any integer type / ნებისმიერი მთელი ტიპი")
    func integerTypes() {
        #expect(UInt8(21).kartuliWords == "ოცდაერთი")
        #expect(Int64(-5).kartuliWords == "მინუს ხუთი")
    }
}

@Suite("Ordinals / რიგობითი რიცხვები")
struct OrdinalTests {
    @Test("Words / სიტყვებით", arguments: SharedRules.cases("numbers/ordinal-words"))
    func words(_ example: SharedCase) throws {
        let n = try #require(example.input.int)
        #expect(n.kartuliOrdinalWords == example.expected.string)
    }

    @Test("Short form / მოკლე ფორმა", arguments: SharedRules.cases("numbers/ordinal-short"))
    func short(_ example: SharedCase) throws {
        let n = try #require(example.input.int)
        #expect(n.kartuliOrdinalShort == example.expected.string)
    }
}

@Suite("Money / ფული")
struct MoneyTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("numbers/money-words"))
    func shared(_ example: SharedCase) throws {
        let minorUnits = try #require(example.input["minorUnits"]?.int)
        let currency: KartuliMoney.Currency = switch try #require(example.input["currency"]?.string) {
        case "dollar": .dollar
        case "euro": .euro
        default: .lari
        }
        let words = KartuliMoney(minorUnits: minorUnits, currency: currency).words(
            includeZeroMajor: example.options["includeZeroMajor"]?.bool ?? false,
            includeZeroMinor: example.options["includeZeroMinor"]?.bool ?? false
        )
        #expect(words == example.expected.string)
    }

    @Test("Swift unit names = shared JSON / Swift-ის ერთეულები = საერთო JSON")
    func unitNamesMatchSharedData() throws {
        let currencies = try #require(SharedRules.json("data/numbers/money")["currencies"])
        let swift: [String: KartuliMoney.Currency] = ["lari": .lari, "dollar": .dollar, "euro": .euro]
        #expect(currencies.object?.count == KartuliMoney.Currency.allCases.count)
        for (name, currency) in swift {
            #expect(currencies[name]?["major"]?.string == currency.majorUnitName)
            #expect(currencies[name]?["minor"]?.string == currency.minorUnitName)
        }
    }

    @Test("Two ways to make the same amount / ერთი თანხა ორი გზით")
    func initializers() {
        #expect(KartuliMoney(minorUnits: 530, currency: .lari) == KartuliMoney(5, 30, .lari))
    }

    @Test("A negative amount keeps its tetri / უარყოფით თანხას თეთრი არ ეკარგება")
    func negativeAmount() {
        let money = KartuliMoney(-5, 30, .lari)
        #expect(money.minorUnits == -530)
        #expect(money.major == 5 && money.minor == 30)
        #expect(money.words() == "მინუს ხუთი ლარი და ოცდაათი თეთრი")
    }
}

@Suite("Alphabetic numerals / ანბანური რიცხვები")
struct AlphabeticNumeralTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("numbers/alphabetic-numeral"))
    func shared(_ example: SharedCase) throws {
        let n = try #require(example.input.int)
        let script: KartuliAlphabeticNumeralScript = example.options["script"]?.string == "asomtavruli" ? .asomtavruli : .mkhedruli
        #expect(n.georgianAlphabeticNumeral(script) == example.expected.string)
    }

    @Test("Swift table = shared JSON table / Swift-ის ცხრილი = საერთო JSON ცხრილი")
    func tableMatchesSharedData() {
        let data = SharedRules.json("data/numbers/alphabetic-numerals")
        func letters(_ key: String) -> [Character]? { data[key]?.array?.compactMap { $0.string?.first } }
        #expect(letters("units") == AlphabeticNumerals.units)
        #expect(letters("tens") == AlphabeticNumerals.tens)
        #expect(letters("hundreds") == AlphabeticNumerals.hundreds)
        #expect(letters("thousands") == AlphabeticNumerals.thousands)
        #expect(data["tenThousand"]?.string?.first == AlphabeticNumerals.tenThousand)
    }
}
