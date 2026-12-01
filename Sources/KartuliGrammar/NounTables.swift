// The tables behind noun forms, adjectives and stems.
// სახელის ფორმების, ზედსართავებისა და ფუძეების ცხრილები.
//
// Shared source: `rules/data/grammar/nouns.json`, `adjectives.json`, `noun-stems.json`; tests compare them.
// საერთო წყარო: `rules/data/grammar/nouns.json`, `adjectives.json`, `noun-stems.json`; ტესტები ადარებს.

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

    static let classes: [NounClass] = [
        NounClass(id: "i", finalLetters: ["ი"], plural: FormRule(.vowelStem, "ები"), forms: [
            .nominative: FormRule(.word, ""), .ergative: FormRule(.stem, "მა"), .dative: FormRule(.stem, "ს"),
            .genitive: FormRule(.vowelStem, "ის"), .instrumental: FormRule(.vowelStem, "ით"),
            .adverbial: FormRule(.vowelStem, "ად"), .inside: FormRule(.stem, "ში"), .on: FormRule(.stem, "ზე"),
            .at: FormRule(.stem, "თან"), .from: FormRule(.vowelStem, "იდან"), .until: FormRule(.vowelStem, "ამდე"),
            .for: FormRule(.vowelStem, "ისთვის"),
        ]),
        // ა and ე drop before ის, ით, იდან, ისთვის: მანქანის, ხის.
        // ა და ე იკვეცება ის, ით, იდან, ისთვის-ის წინ: მანქანის, ხის.
        NounClass(id: "a", finalLetters: ["ა"], plural: FormRule(.vowelStem, "ები"), forms: vowelDropping),
        NounClass(id: "e", finalLetters: ["ე"], plural: FormRule(.word, "ები"), forms: vowelDropping),
        NounClass(id: "ou", finalLetters: ["ო", "უ"], plural: FormRule(.word, "ები"), forms: [
            .nominative: FormRule(.word, ""), .ergative: FormRule(.word, "მ"), .dative: FormRule(.word, "ს"),
            .genitive: FormRule(.word, "ს"), .instrumental: FormRule(.word, "თი"), .adverbial: FormRule(.word, "დ"),
            .inside: FormRule(.word, "ში"), .on: FormRule(.word, "ზე"), .at: FormRule(.word, "სთან"),
            .from: FormRule(.word, "დან"), .until: FormRule(.word, "მდე"), .for: FormRule(.word, "სთვის"),
        ]),
    ]

    private static let vowelDropping: [KartuliNounForm: FormRule] = [
        .nominative: FormRule(.word, ""), .ergative: FormRule(.word, "მ"), .dative: FormRule(.word, "ს"),
        .genitive: FormRule(.vowelStem, "ის"), .instrumental: FormRule(.vowelStem, "ით"),
        .adverbial: FormRule(.word, "დ"), .inside: FormRule(.word, "ში"), .on: FormRule(.word, "ზე"),
        .at: FormRule(.word, "სთან"), .from: FormRule(.vowelStem, "იდან"), .until: FormRule(.word, "მდე"),
        .for: FormRule(.vowelStem, "ისთვის"),
    ]

    /// Latin words and numbers: „iPhone-ზე“. / ლათინური სიტყვები და რიცხვები.
    static let attachedSeparator = "-"
    static let attachedPlural = "ები"
    static let attachedEndings: [KartuliNounForm: String] = [
        .nominative: "", .ergative: "მა", .dative: "ს", .genitive: "ის", .instrumental: "ით", .adverbial: "ად",
        .inside: "ში", .on: "ზე", .at: "თან", .from: "იდან", .until: "ამდე", .for: "ისთვის",
    ]

    /// Stems confirmed by a native speaker (months). / დადასტურებული ფუძეები (თვეები).
    static let knownStems: [String: String] = [
        "იანვარი": "იანვრ",
        "თებერვალი": "თებერვლ",
        "სექტემბერი": "სექტემბრ",
        "ოქტომბერი": "ოქტომბრ",
        "ნოემბერი": "ნოემბრ",
        "დეკემბერი": "დეკემბრ",
    ]

    /// Adjectives before a noun (A1-A3). / ზედსართავები სახელის წინ (A1-A3).
    static let adjectiveChangingFinalLetter: Character = "ი"
    static let adjectiveForms: [KartuliNounForm: FormRule] = [
        .nominative: FormRule(.word, ""), .ergative: FormRule(.stem, "მა"), .dative: FormRule(.stem, ""),
        .genitive: FormRule(.word, ""), .instrumental: FormRule(.word, ""), .adverbial: FormRule(.stem, ""),
        .inside: FormRule(.stem, ""), .on: FormRule(.stem, ""), .at: FormRule(.stem, ""),
        .from: FormRule(.word, ""), .until: FormRule(.stem, ""), .for: FormRule(.word, ""),
    ]

    /// Stems for search (G8, S1-S4). / ფუძეები ძებნისთვის.
    static let formEndings: [String] = [
        "ისთვის", "სთვის", "იდან", "ამდე", "სთან", "თან", "დან", "მდე",
        "ში", "ზე", "ის", "ით", "თი", "ად", "მა", "დ", "მ", "ს", "ი",
    ]
    static let pluralMarker = "ებ"
    static let droppedFinalVowels: [String] = ["ა", "ე", "ი"]
    static let minimumStemLength = 3
}
