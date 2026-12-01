// Tests for Georgian typography. Rules confirmed by Lasha on 2026-11-29.
// ტესტები ქართული ტიპოგრაფიისთვის. წესები დაადასტურა Lasha-მ 2026-11-29-ს.
//
// Examples live in `rules/tests/typography/*.json`, shared with the other language ports.
// მაგალითები `rules/tests/typography/*.json`-შია, საერთო სხვა ენების ვერსიებთან.

import Testing
import KartuliTestSupport
@testable import KartuliTypography

@Suite("Typography / ტიპოგრაფია")
struct TypographyTests {
    @Test("Fixes / გასწორება", arguments: SharedRules.cases("typography/fix"))
    func fix(_ example: SharedCase) throws {
        let text = try #require(example.input.string)
        let options: KartuliTypographyOptions = example.options["quotes"]?.bool == false ? [] : .default
        #expect(text.kartuliTypographyFixed(options) == example.expected.string)
    }

    @Test("Issues / შეცდომები", arguments: SharedRules.cases("typography/issues"))
    func issues(_ example: SharedCase) throws {
        let text = try #require(example.input.string)
        let expected = try #require(example.expected.array).map { item in
            KartuliTypographyIssue(
                kind: item["kind"]?.string == "unbalancedQuote" ? .unbalancedQuote : .nonGeorgianQuotes,
                offset: item["offset"]?.int ?? -1,
                found: item["found"]?.string?.first ?? " ",
                suggestion: item["suggestion"]?.string?.first
            )
        }
        #expect(text.kartuliTypographyIssues == expected)
    }

    @Test("Quoted / ბრჭყალებში", arguments: SharedRules.cases("typography/quoted"))
    func quoted(_ example: SharedCase) throws {
        #expect(try #require(example.input.string).kartuliQuoted() == example.expected.string)
    }

    @Test("Word count / სიტყვების თვლა", arguments: SharedRules.cases("typography/word-count"))
    func wordCount(_ example: SharedCase) throws {
        #expect(try #require(example.input.string).kartuliWordCount == example.expected.int)
    }

    @Test("Swift quotes = shared JSON / Swift-ის ბრჭყალები = საერთო JSON")
    func quotesMatchSharedData() {
        let data = SharedRules.json("data/typography/quotes")
        #expect(data["open"]?.string?.first == GeorgianQuotes.open)
        #expect(data["close"]?.string?.first == GeorgianQuotes.close)
    }
}
