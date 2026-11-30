import Testing
@testable import KartuliGrammar

// G1-G10 confirmed by Lasha (2026-11-30), and the extra forms in `MoreFormsTests` after review of PR #13.
// G1-G10 დადასტურებულია, `MoreFormsTests`-ის ფორმებიც - PR #13-ის განხილვის შემდეგ.

func forms(_ noun: KartuliNoun, _ list: [KartuliNounForm]) -> [String] { list.map { noun.form($0) } }

@Suite("Confirmed forms / დადასტურებული ფორმები")
struct ConfirmedTests {
    @Test func consonantStem() {
        // G1 + G2 with ფაილი. / G1 და G2, ფაილი.
        #expect(forms(KartuliNoun("ფაილი"), KartuliNounForm.allCases) == [
            "ფაილი", "ფაილმა", "ფაილს", "ფაილის", "ფაილით", "ფაილად",
            "ფაილში", "ფაილზე", "ფაილთან", "ფაილიდან", "ფაილამდე", "ფაილისთვის",
        ])
    }

    @Test func vowelStems() {
        // G4. / G4.
        let list: [KartuliNounForm] = [.ergative, .dative, .genitive, .instrumental, .inside, .from]
        #expect(forms(KartuliNoun("მანქანა"), list) == ["მანქანამ", "მანქანას", "მანქანის", "მანქანით", "მანქანაში", "მანქანიდან"])
        #expect(forms(KartuliNoun("ხე"), list) == ["ხემ", "ხეს", "ხის", "ხით", "ხეში", "ხიდან"])
        #expect(forms(KartuliNoun("რადიო"), list) == ["რადიომ", "რადიოს", "რადიოს", "რადიოთი", "რადიოში", "რადიოდან"])
        #expect(forms(KartuliNoun("ბუ"), list) == ["ბუმ", "ბუს", "ბუს", "ბუთი", "ბუში", "ბუდან"])
    }

    @Test func monthsAndWeekdays() {
        // The Dates tables (D2, D3) follow from the same rules. / Dates-ის ცხრილები იმავე წესებიდან გამოდის.
        let list: [KartuliNounForm] = [.genitive, .dative, .inside, .until, .from]
        #expect(forms(KartuliNoun("ნოემბერი"), list) == ["ნოემბრის", "ნოემბერს", "ნოემბერში", "ნოემბრამდე", "ნოემბრიდან"])
        #expect(forms(KartuliNoun("თებერვალი"), list) == ["თებერვლის", "თებერვალს", "თებერვალში", "თებერვლამდე", "თებერვლიდან"])
        #expect(forms(KartuliNoun("მარტი"), list) == ["მარტის", "მარტს", "მარტში", "მარტამდე", "მარტიდან"])
        #expect(forms(KartuliNoun("აგვისტო"), list) == ["აგვისტოს", "აგვისტოს", "აგვისტოში", "აგვისტომდე", "აგვისტოდან"])
        let weekday: [KartuliNounForm] = [.genitive, .dative, .until, .from]
        #expect(forms(KartuliNoun("ორშაბათი"), weekday) == ["ორშაბათის", "ორშაბათს", "ორშაბათამდე", "ორშაბათიდან"])
        #expect(forms(KartuliNoun("კვირა"), weekday) == ["კვირის", "კვირას", "კვირამდე", "კვირიდან"])
    }

    @Test func appStem() {
        // G3: stems are never guessed; the app gives them. / G3: ფუძე არ გამოიცნობა, აპი აძლევს.
        #expect(KartuliNoun("ფანჯარა", syncopatedStem: "ფანჯრ").form(.genitive) == "ფანჯრის")
        #expect(KartuliNoun("ფანჯარა").form(.genitive) == "ფანჯარის")  // no stem given: no guessing
    }

    @Test func plural() {
        // G6: only -ები. / G6: მხოლოდ -ები.
        #expect(KartuliNoun("ფაილი").plural.word == "ფაილები")
        #expect(KartuliNoun("ფაილი").plural.form(.inside) == "ფაილებში")
    }

    @Test func counted() {
        // G5. / G5.
        let file = KartuliNoun("ფაილი")
        #expect(5.kartuliCounted(file) == "5 ფაილი")
        #expect(5.kartuliCounted(file, .inside) == "5 ფაილში")
        #expect(5.kartuliCounted(file, .genitive) == "5 ფაილის")
        #expect(5.kartuliCounted(file, .inside, inWords: true) == "ხუთ ფაილში")
        #expect(5.kartuliCounted(file, .genitive, inWords: true) == "ხუთი ფაილის")
        // G5: one is written too, „1 ფაილი“. / G5: ერთიც იწერება, „1 ფაილი“.
        #expect(1.kartuliCounted(file) == "1 ფაილი")
        #expect(1.kartuliCounted(file, inWords: true) == "ერთი ფაილი")
    }

    @Test func attached() {
        // G7: always with a hyphen. / G7: ყოველთვის დეფისით.
        #expect("iPhone".kartuliAttached(.on) == "iPhone-ზე")
        #expect("iPhone".kartuliAttached(.genitive) == "iPhone-ის")
        #expect("Wi-Fi".kartuliAttached(.instrumental) == "Wi-Fi-ით")
        #expect("5".kartuliAttached(.inside) == "5-ში")
        #expect("2026".kartuliAttached(.genitive) == "2026-ის")
        #expect(KartuliNoun("iPhone").form(.on) == "iPhone-ზე")
    }
}

/// More forms built by the same patterns, confirmed in the review of PR #13.
/// იმავე წესით აგებული ფორმები, დადასტურებული PR #13-ის განხილვისას.
@Suite("More forms / დამატებითი ფორმები")
struct MoreFormsTests {
    @Test func vowelStemsOtherForms() {
        let list: [KartuliNounForm] = [.adverbial, .on, .at, .until, .for]
        #expect(forms(KartuliNoun("მანქანა"), list) == ["მანქანად", "მანქანაზე", "მანქანასთან", "მანქანამდე", "მანქანისთვის"])
        #expect(forms(KartuliNoun("ხე"), list) == ["ხედ", "ხეზე", "ხესთან", "ხემდე", "ხისთვის"])
        #expect(forms(KartuliNoun("რადიო"), list) == ["რადიოდ", "რადიოზე", "რადიოსთან", "რადიომდე", "რადიოსთვის"])
    }

    @Test func monthsOtherForms() {
        #expect(forms(KartuliNoun("ნოემბერი"), [.ergative, .instrumental, .adverbial, .for]) ==
            ["ნოემბერმა", "ნოემბრით", "ნოემბრად", "ნოემბრისთვის"])
    }

    @Test func plurals() {
        // Plural nominative. / მრავლობითის სახელობითი.
        #expect(KartuliNoun("მანქანა").plural.word == "მანქანები")
        #expect(KartuliNoun("ხე").plural.word == "ხეები")
        #expect(KartuliNoun("რადიო").plural.word == "რადიოები")
        // The plural declines like an -ი noun. / მრავლობითი -ი-ზე დაბოლოებული სახელივით იბრუნვის.
        #expect(KartuliNoun("ფაილი").plural.form(.genitive) == "ფაილების")
    }

    @Test func countedWords() {
        let file = KartuliNoun("ფაილი")
        #expect(5.kartuliCounted(file, .ergative, inWords: true) == "ხუთმა ფაილმა")
        #expect(5.kartuliCounted(file, .instrumental, inWords: true) == "ხუთი ფაილით")
        #expect(8.kartuliCounted(file, .inside, inWords: true) == "რვა ფაილში")
        #expect(25.kartuliCounted(file, .inside, inWords: true) == "ოცდახუთ ფაილში")
    }

    @Test func attachedOther() {
        #expect("iPhone".kartuliAttached(.ergative) == "iPhone-მა")
        #expect("iPhone".kartuliAttached(.from) == "iPhone-იდან")
        #expect("iPhone".kartuliAttached(.at) == "iPhone-თან")
    }
}
