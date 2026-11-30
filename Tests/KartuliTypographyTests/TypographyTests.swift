// Tests for Georgian typography. Rules confirmed by Lasha on 2026-11-29.
// ტესტები ქართული ტიპოგრაფიისთვის. წესები დაადასტურა Lasha-მ 2026-11-29-ს.

import Testing
@testable import KartuliTypography

@Suite("Quotes / ბრჭყალები")
struct QuoteTests {
    @Test("Wrap in Georgian quotes / ქართულ ბრჭყალებში ჩასმა")
    func quoted() {
        #expect("თბილისი".kartuliQuoted() == "„თბილისი“")
    }

    @Test("Straight, curly and angle quotes around Georgian → „…“ / ქართულის გარშემო ბრჭყალები → „…“",
          arguments: [
              ("ფილმი \"ჯარისკაცის მამა\"", "ფილმი „ჯარისკაცის მამა“"),
              ("ფილმი “ჯარისკაცის მამა”", "ფილმი „ჯარისკაცის მამა“"),
              ("ფილმი «ჯარისკაცის მამა»", "ფილმი „ჯარისკაცის მამა“"),
              ("\"საგზაო შემთხვევა\" და \"საგზაო ნიშანი\"", "„საგზაო შემთხვევა“ და „საგზაო ნიშანი“"),
          ])
    func fixQuotes(input: String, expected: String) {
        #expect(input.kartuliTypographyFixed() == expected)
    }

    @Test("Mixed content gets Georgian quotes / შერეულ შიგთავსს ქართული ბრჭყალი")
    func mixed() {
        #expect("აპი \"Right of Way - საგზაო წესები\"".kartuliTypographyFixed()
            == "აპი „Right of Way - საგზაო წესები“")
        #expect("\"iPhone-ის\" ეკრანი".kartuliTypographyFixed() == "„iPhone-ის“ ეკრანი")
    }

    @Test("Non-Georgian content stays unchanged / არაქართული შიგთავსი უცვლელია")
    func nonGeorgian() {
        #expect("დააჭირე \"Save\" ღილაკს".kartuliTypographyFixed() == "დააჭირე \"Save\" ღილაკს")
        #expect("ღილაკი «OK»".kartuliTypographyFixed() == "ღილაკი «OK»")
        #expect("ვერსია \"17.2\"".kartuliTypographyFixed() == "ვერსია \"17.2\"")
        #expect("Press \"Save\"".kartuliTypographyFixed() == "Press \"Save\"")
    }

    @Test("Single quotes stay unchanged / ერთმაგი ბრჭყალი უცვლელია")
    func singleQuotes() {
        #expect("სიტყვა 'თბილისი'".kartuliTypographyFixed() == "სიტყვა 'თბილისი'")
        #expect("ts'q'alt'ubo - წყალტუბო".kartuliTypographyFixed() == "ts'q'alt'ubo - წყალტუბო")
    }

    @Test("Nested quotes use the same pair / ჩადგმული ბრჭყალი იგივე წყვილით")
    func nested() {
        #expect("მან თქვა: “წიგნი «ვეფხისტყაოსანი» წავიკითხე”".kartuliTypographyFixed()
            == "მან თქვა: „წიგნი „ვეფხისტყაოსანი“ წავიკითხე“")
        // Already correct text is unchanged. / უკვე სწორი ტექსტი უცვლელია.
        let correct = "მან თქვა: „წიგნი „ვეფხისტყაოსანი“ წავიკითხე“"
        #expect(correct.kartuliTypographyFixed() == correct)
        #expect(correct.kartuliTypographyIssues.isEmpty)
    }

    @Test("Unbalanced quotes are reported, not fixed / წყვილის გარეშე ბრჭყალი ჩანს, მაგრამ არ სწორდება")
    func unbalanced() {
        let text = "ფილმი \"ჯარისკაცის მამა"
        #expect(text.kartuliTypographyFixed() == text)
        #expect(text.kartuliTypographyIssues == [
            TypographyIssue(kind: .unbalancedQuote, offset: 6, found: "\"", suggestion: nil),
        ])
    }

    @Test("Quote fixes can be turned off / ბრჭყალების გასწორება ითიშება")
    func optionOff() {
        #expect("\"თბილისი\" — დედაქალაქი".kartuliTypographyFixed([.emDash]) == "\"თბილისი\" - დედაქალაქი")
    }
}

@Suite("Dashes / ტირე")
struct DashTests {
    @Test("Em dash → hyphen, spacing unchanged / em dash → დეფისი, ჰარები უცვლელი")
    func emDash() {
        #expect("თბილისი — საქართველოს დედაქალაქი".kartuliTypographyFixed() == "თბილისი - საქართველოს დედაქალაქი")
        #expect("თბილისი—დედაქალაქი".kartuliTypographyFixed() == "თბილისი-დედაქალაქი")
    }

    // ⚠️ Provisional: en dash rule to be confirmed. / ⚠️ წინასწარი: en dash-ის წესი დასადასტურებელია.
    @Test("En dash → hyphen / en dash → დეფისი")
    func enDash() {
        #expect("2020–2026 წლები".kartuliTypographyFixed() == "2020-2026 წლები")
        #expect("2020–2026 წლები".kartuliTypographyFixed([.quotes, .emDash]) == "2020–2026 წლები")
    }

    @Test("Hyphens and non-Georgian strings stay / დეფისი და არაქართული სტრიქონები რჩება")
    func unchanged() {
        #expect("iPhone-ის ეკრანი, მე-5 კლასი".kartuliTypographyFixed() == "iPhone-ის ეკრანი, მე-5 კლასი")
        #expect("Tbilisi — the capital".kartuliTypographyFixed() == "Tbilisi — the capital")
    }

    @Test("Issues list / შეცდომების სია")
    func issues() {
        let issues = "ფილმი \"მამა\" — 1964".kartuliTypographyIssues
        #expect(issues.map(\.kind) == [.nonGeorgianQuotes, .nonGeorgianQuotes, .emDash])
        #expect(issues.map(\.offset) == [6, 11, 13])
        #expect(issues.map(\.suggestion) == ["„", "“", "-"])
        #expect("Tbilisi — the capital".kartuliTypographyIssues.isEmpty)
    }
}

@Suite("Word count / სიტყვების თვლა")
struct WordCountTests {
    @Test("Counted like English / ითვლება როგორც ინგლისურში", arguments: [
        ("საგზაო შემთხვევა", 2),
        ("iPhone-ის ეკრანი 6.1 დიუმია", 4),
        ("ქართულ-ინგლისური ლექსიკონი", 2),
        ("მე-5 კლასი", 2),
        ("2026 წელი", 2),
        ("ფასი: 25 ₾ - ფასდაკლებით", 3),
        ("  ", 0),
        ("", 0),
        ("თბილისი,ქუთაისი", 1),
    ])
    func count(text: String, words: Int) {
        #expect(text.kartuliWordCount == words)
    }
}
