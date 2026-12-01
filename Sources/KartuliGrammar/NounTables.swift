// The tables behind noun forms, adjectives and stems.
// სახელის ფორმების, ზედსართავებისა და ფუძეების ცხრილები.
//
// The tables are generated from `rules/data/grammar/nouns.json`, `adjectives.json`, `noun-stems.json`
// into SharedRules.generated.swift. / ცხრილები გენერირდება SharedRules.generated.swift-ში.

/// One form: a base and an ending. / ერთი ფორმა: ფუძე და დაბოლოება.
struct FormRule: Sendable, Hashable {
    enum Base: String, Sendable, Hashable {
        /// The whole nominative: მანქანა-ში. / მთელი სახელობითი.
        case word
        /// The word without its final vowel: ფაილ-ში. / სიტყვა ბოლო ხმოვნის გარეშე.
        case stem
        /// The syncopated stem if known, otherwise `stem`: ნოემბრ-ის. / შეკვეცილი ფუძე, თუ ცნობილია.
        case vowelStem
    }

    let base: Base
    let ending: String

    init(_ base: Base, _ ending: String) {
        self.base = base
        self.ending = ending
    }
}

/// Forms of the nouns that end in the same letters. / ერთნაირად დაბოლოებული სახელების ფორმები.
struct NounClass: Sendable {
    let id: String
    let finalLetters: [Character]
    let plural: FormRule
    let forms: [KartuliNounForm: FormRule]

    func rule(for form: KartuliNounForm) -> FormRule { forms[form] ?? FormRule(.word, "") }
}

enum NounTables {
    static func nounClass(endingWith letter: Character) -> NounClass? {
        classes.first { $0.finalLetters.contains(letter) }
    }

    // Tables: SharedRules.generated.swift. / ცხრილები: SharedRules.generated.swift.
}
