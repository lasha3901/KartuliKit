// Tests for prices and phone numbers.
// ტესტები: ფასები და ტელეფონის ნომრები.
//
// Rules confirmed by Lasha (2026-11-30): F1-F5. Examples live in `rules/tests/format/*.json`,
// tables in `rules/data/format/*.json`, shared with the other language ports.
// ლაშას მიერ დადასტურებული წესები (F1-F5). მაგალითები `rules/tests/format/*.json`-შია,
// ცხრილები `rules/data/format/*.json`-ში, საერთო სხვა ენების ვერსიებთან.

import Testing
import KartuliNumbers
import KartuliTestSupport
@testable import KartuliFormat

@Suite("Prices / ფასები")
struct PriceTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("format/price"))
    func shared(_ example: SharedCase) throws {
        let minorUnits = try #require(example.input["minorUnits"]?.int)
        let currency: KartuliMoney.Currency = switch example.input["currency"]?.string {
        case "dollar": .dollar
        case "euro": .euro
        default: .lari
        }
        let alwaysShowsMinor = example.options["alwaysShowsMinor"]?.bool ?? false
        #expect(KartuliMoney(minorUnits: minorUnits, currency: currency).formatted(alwaysShowsMinor: alwaysShowsMinor)
            == example.expected.string)
    }

    @Test("Grouping / დაჯგუფება", arguments: SharedRules.cases("format/grouped"))
    func grouping(_ example: SharedCase) throws {
        let value = try #require(example.input.int)
        #expect(kartuliGrouped(value) == example.expected.string)
    }

    @Test("Swift signs = shared JSON / Swift-ის ნიშნები = საერთო JSON")
    func symbolsMatchSharedData() {
        let data = SharedRules.json("data/format/price")
        #expect(data["symbols"]?["lari"]?.string == KartuliMoney.Currency.lari.symbol)
        #expect(data["symbols"]?["dollar"]?.string == KartuliMoney.Currency.dollar.symbol)
        #expect(data["symbols"]?["euro"]?.string == KartuliMoney.Currency.euro.symbol)
        #expect(data["symbols"]?.object?.count == KartuliMoney.Currency.allCases.count)
    }
}

@Suite("Phone numbers / ტელეფონის ნომრები")
struct PhoneTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("format/phone-number"))
    func shared(_ example: SharedCase) throws {
        let text = try #require(example.input.string)
        let number = KartuliPhoneNumber(text)
        guard let expected = example.expected.object else {
            #expect(number == nil)
            return
        }
        let parsed = try #require(number)
        if let value = expected["nationalNumber"] { #expect(parsed.nationalNumber == value.string) }
        if let value = expected["kind"] { #expect((parsed.kind == .mobile ? "mobile" : "landline") == value.string) }
        if let value = expected["areaCode"] { #expect(parsed.areaCode == value.string) }
        if let value = expected["international"] { #expect(parsed.formatted() == value.string) }
        if let value = expected["local"] { #expect(parsed.formatted(.local) == value.string) }
        if let value = expected["e164"] { #expect(parsed.e164 == value.string) }
        // F3: output never has dashes. / F3: გამოსავალში ტირე არასდროს არის.
        #expect(!parsed.formatted().contains("-") && !parsed.formatted(.local).contains("-"))
    }

    @Test("Swift groups = shared JSON / Swift-ის ჯგუფები = საერთო JSON")
    func groupsMatchSharedData() {
        let groups = SharedRules.json("data/format/phone-number")["groups"]
        func sizes(_ key: String) -> [Int]? { groups?[key]?.array?.compactMap(\.int) }
        #expect(sizes("mobile") == KartuliPhoneNumber.groups.mobile)
        #expect(sizes("landlineTwoDigitArea") == KartuliPhoneNumber.groups.landlineTwoDigitArea)
        #expect(sizes("landlineThreeDigitArea") == KartuliPhoneNumber.groups.landlineThreeDigitArea)
    }
}
