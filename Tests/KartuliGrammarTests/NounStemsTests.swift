import Testing
@testable import KartuliGrammar

// Stems for search, G8 / S1-S4 confirmed by Lasha (2026-11-30).
// ფუძეები ძებნისთვის, G8 / S1-S4 დაადასტურა Lasha-მ (2026-11-30).

@Suite("Noun stems / სახელის ფუძეები")
struct NounStemsTests {
    @Test("Forms of one noun share a stem / ერთი სახელის ფორმებს საერთო ფუძე აქვს", arguments: [
        ("თბილისი", "თბილის"), ("თბილისში", "თბილის"), ("ფაილს", "ფაილ"), ("ფაილმა", "ფაილ"),
        ("ფაილიდან", "ფაილ"), ("ფაილისთვის", "ფაილ"), ("მანქანა", "მანქან"), ("მანქანის", "მანქან"),
        ("მანქანასთან", "მანქანა"), ("რადიოთი", "რადიო"), ("რადიოსთვის", "რადიო"),
        ("იანვრის", "იანვარ"), ("იანვარში", "იანვარ"), ("ნოემბრიდან", "ნოემბერ"),
    ])
    func shared(word: String, stem: String) {
        #expect(word.kartuliNounStems.contains(stem))
    }

    @Test("Every confirmed form of a noun meets its nominative / ყველა ფორმა სახელობითს ხვდება", arguments: [
        "ფაილი", "მანქანა", "რადიო", "ნოემბერი", "კომპიუტერი",
    ])
    func allForms(word: String) {
        let noun = KartuliNoun(word)
        let base = word.kartuliNounStems
        for form in KartuliNounForm.allCases {
            #expect(!noun.form(form).kartuliNounStems.isDisjoint(with: base), "\(noun.form(form))")
            #expect(!noun.plural.form(form).kartuliNounStems.isDisjoint(with: base), "\(noun.plural.form(form))")
        }
    }

    @Test("The vocative is not a form (G1): ო is never dropped / წოდებითი ფორმა არაა (G1): ო არ იკვეცება")
    func vocative() {
        #expect(!"თბილისო".kartuliNounStems.contains("თბილის"))
    }

    @Test("Plural (S4) / მრავლობითი (S4)")
    func plural() {
        #expect("ფაილებში".kartuliNounStems.contains("ფაილ"))
        #expect("ფაილები".kartuliNounStems.contains("ფაილ"))
        #expect("მანქანების".kartuliNounStems.contains("მანქან"))
    }

    @Test("Stems shorter than 3 letters are not used (S2) / 3 ასოზე მოკლე ფუძე არ გამოიყენება (S2)")
    func short() {
        #expect(!"ხეზე".kartuliNounStems.contains("ხე"))
        #expect("ხე".kartuliNounStems.isEmpty)
        #expect(!"ხის".kartuliNounStems.contains("ხ"))
        #expect(!"მზე".kartuliNounStems.contains("მზ"))
    }
}
