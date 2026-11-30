// Tests for Georgian search. Rules confirmed by Lasha on 2026-11-29.
// ტესტები ქართული ძებნისთვის. წესები დაადასტურა Lasha-მ 2026-11-29-ს.

import Testing
@testable import KartuliSearch

@Suite("Search keys / საძიებო გასაღებები")
struct KeyTests {
    @Test("Text keys / ტექსტის გასაღებები")
    func textKeys() {
        let search = KartuliSearch()
        #expect(search.key(for: "ᲗᲑᲘᲚᲘᲡᲘ, ქუთაისი") == "tbilisi kutaisi")
        #expect(search.key(for: "წყალტუბო") == "tsqaltubo")
        #expect(search.key(for: "Right of Way - საგზაო წესები") == "right of way sagzao tsesebi")
    }
}

@Suite("Matching / დამთხვევა")
struct MatchTests {
    @Test("Georgian, Mtavruli and official Latin / ქართული, მთავრული, ოფიციალური ლათინური", arguments: [
        ("თბილისი", "თბილისი"), ("ᲗᲑᲘᲚᲘᲡᲘ", "თბილისი"), ("tbilisi", "თბილისი"), ("Tbilisi", "თბილისი"),
        ("tbilisi", "ᲗᲑᲘᲚᲘᲡᲘ"), ("kutaisi", "ქუთაისი"), ("mtskheta", "მცხეთა"), ("shota", "შოთა"),
        ("khachapuri", "ხაჭაპური"), ("tsqaltubo", "წყალტუბო"), ("ts'q'alt'ubo", "წყალტუბო"),
        ("Zugdidi", "ზუგდიდი"), ("sakartvelo", "საქართველო"),
    ])
    func official(query: String, text: String) {
        #expect(text.kartuliMatches(query))
    }

    @Test("Keyboard layout and Shift / კლავიატურის განლაგება და Shift", arguments: [
        ("saqartvelo", "საქართველო"), ("saqarTvelo", "საქართველო"), ("wyali", "წყალი"),
        ("Wiqa", "ჭიქა"), ("Cemi", "ჩემი"), ("Rvino", "ღვინო"), ("Jangi", "ჟანგი"), ("Zma", "ძმა"),
        ("Sen", "შენ"), ("xelSekruleba", "ხელშეკრულება"), ("gamarjoba", "გამარჯობა"),
    ])
    func layout(query: String, text: String) {
        #expect(text.kartuliMatches(query))
    }

    @Test("Informal habits / არაფორმალური ჩვევები", arguments: [
        ("xachapuri", "ხაჭაპური"), ("gvino", "ღვინო"), ("djavakheti", "ჯავახეთი"),
        ("wyaltubo", "წყალტუბო"), ("wiqa", "ჭიქა"), ("yvavili", "ყვავილი"),
    ])
    func informal(query: String, text: String) {
        #expect(text.kartuliMatches(query))
    }

    @Test("Aspirate/ejective pairs both match / მკვეთრი და ფშვინვიერი ორივე ემთხვევა")
    func pairs() {
        #expect("თბილისი".kartuliMatches("ტბილისი"))
        #expect("კუდი".kartuliMatches("kudi"))
        #expect("ქუდი".kartuliMatches("kudi"))
    }

    @Test("Prefix / prefix")
    func prefix() {
        #expect("თბილისი".kartuliMatches("tbil"))
        #expect("თბილისი".kartuliMatches("თბილ"))
        #expect("თბილისში".kartuliMatches("tbilis"))
        let exactOnly = KartuliSearch(options: .init(matchesPrefix: false, typoTolerance: .none))
        #expect(!exactOnly.matches("tbil", in: "თბილისი"))
    }

    @Test("Typos by word length / შეცდომები სიტყვის სიგრძით")
    func typos() {
        #expect("თბილისი".kartuliMatches("tbilsii"))      // swap, 7 letters → 1 / გადანაცვლება
        #expect("თბილისი".kartuliMatches("tbiliso"))      // 1 typo
        #expect(!"თბილისი".kartuliMatches("tbalaso"))     // 3 typos
        #expect("საქართველო".kartuliMatches("sakartvleo")) // 10 letters → 2
        #expect(!"ძმა".kartuliMatches("zmo"))             // 3 letters → 0
        #expect(!"თბილისი".kartuliMatches("tbiliso", options: .init(typoTolerance: .none)))
    }

    @Test("All query words must match / მოთხოვნის ყველა სიტყვა უნდა დაემთხვეს")
    func multiword() {
        #expect("საგზაო შემთხვევა თბილისში".kartuliMatches("sagzao tbilisi"))
        #expect(!"საგზაო შემთხვევა".kartuliMatches("sagzao batumi"))
        #expect("საგზაო შემთხვევა".kartuliMatches(""))
    }

    @Test("Latin text is searchable too / ლათინური ტექსტიც იძებნება")
    func latin() {
        #expect("Right of Way".kartuliMatches("right"))
        #expect("iPhone-ის ეკრანი".kartuliMatches("iphone ekrani"))
    }
}

@Suite("Ranking / რანჟირება")
struct RankingTests {
    @Test("Best first / საუკეთესო პირველი")
    func ranking() {
        let cities = ["ბათუმი", "თბილისი", "წყალტუბო", "თბილისის ზღვა"]
        #expect(cities.kartuliSearch("tbilisi") { $0 } == ["თბილისი", "თბილისის ზღვა"])
        #expect(cities.kartuliSearch("wyaltubo") { $0 } == ["წყალტუბო"])
        #expect(cities.kartuliSearch("ბათუმი") { $0 } == ["ბათუმი"])
    }

    @Test("Scores / ქულები")
    func scores() {
        let search = KartuliSearch()
        #expect(search.score("tbilisi", in: "თბილისი") == 1.0)
        #expect(search.score("tbil", in: "თბილისი") == 0.9)
        #expect(search.score("batumi", in: "თბილისი") == nil)
    }
}

extension StringProtocol {
    func kartuliMatches(_ query: String, options: KartuliSearch.Options) -> Bool {
        KartuliSearch(options: options).matches(query, in: self)
    }
}
