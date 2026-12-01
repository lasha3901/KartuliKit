// Generated from rules/data/grammar/nouns.json, rules/data/grammar/adjectives.json, rules/data/grammar/noun-stems.json by swift/Tools/RulesGenerator.
// Do not edit: change the JSON and run `swift run --package-path swift/Tools/RulesGenerator rules-generator`.
// გენერირებულია swift/Tools/RulesGenerator-ით. არ შეცვალო: შეცვალე JSON და გაუშვი ზემოთ მოცემული ბრძანება.

extension NounTables {
    static let classes: [NounClass] = [
        NounClass(
            id: "i", finalLetters: ["ი"], plural: FormRule(.vowelStem, "ები"),
            forms: [
                .nominative: FormRule(.word, ""), .ergative: FormRule(.stem, "მა"), .dative: FormRule(.stem, "ს"),
                .genitive: FormRule(.vowelStem, "ის"), .instrumental: FormRule(.vowelStem, "ით"), .adverbial: FormRule(.vowelStem, "ად"),
                .inside: FormRule(.stem, "ში"), .on: FormRule(.stem, "ზე"), .at: FormRule(.stem, "თან"),
                .from: FormRule(.vowelStem, "იდან"), .until: FormRule(.vowelStem, "ამდე"), .`for`: FormRule(.vowelStem, "ისთვის"),
            ]
        ),
        NounClass(
            id: "a", finalLetters: ["ა"], plural: FormRule(.vowelStem, "ები"),
            forms: [
                .nominative: FormRule(.word, ""), .ergative: FormRule(.word, "მ"), .dative: FormRule(.word, "ს"),
                .genitive: FormRule(.vowelStem, "ის"), .instrumental: FormRule(.vowelStem, "ით"), .adverbial: FormRule(.word, "დ"),
                .inside: FormRule(.word, "ში"), .on: FormRule(.word, "ზე"), .at: FormRule(.word, "სთან"),
                .from: FormRule(.vowelStem, "იდან"), .until: FormRule(.word, "მდე"), .`for`: FormRule(.vowelStem, "ისთვის"),
            ]
        ),
        NounClass(
            id: "e", finalLetters: ["ე"], plural: FormRule(.word, "ები"),
            forms: [
                .nominative: FormRule(.word, ""), .ergative: FormRule(.word, "მ"), .dative: FormRule(.word, "ს"),
                .genitive: FormRule(.vowelStem, "ის"), .instrumental: FormRule(.vowelStem, "ით"), .adverbial: FormRule(.word, "დ"),
                .inside: FormRule(.word, "ში"), .on: FormRule(.word, "ზე"), .at: FormRule(.word, "სთან"),
                .from: FormRule(.vowelStem, "იდან"), .until: FormRule(.word, "მდე"), .`for`: FormRule(.vowelStem, "ისთვის"),
            ]
        ),
        NounClass(
            id: "ou", finalLetters: ["ო", "უ"], plural: FormRule(.word, "ები"),
            forms: [
                .nominative: FormRule(.word, ""), .ergative: FormRule(.word, "მ"), .dative: FormRule(.word, "ს"),
                .genitive: FormRule(.word, "ს"), .instrumental: FormRule(.word, "თი"), .adverbial: FormRule(.word, "დ"),
                .inside: FormRule(.word, "ში"), .on: FormRule(.word, "ზე"), .at: FormRule(.word, "სთან"),
                .from: FormRule(.word, "დან"), .until: FormRule(.word, "მდე"), .`for`: FormRule(.word, "სთვის"),
            ]
        ),
    ]

    /// Latin words and numbers: „iPhone-ზე“. / ლათინური სიტყვები და რიცხვები.
    static let attachedSeparator = "-"
    static let attachedPlural = "ები"
    static let attachedEndings: [KartuliNounForm: String] = [
        .nominative: "", .ergative: "მა", .dative: "ს", .genitive: "ის",
        .instrumental: "ით", .adverbial: "ად", .inside: "ში", .on: "ზე",
        .at: "თან", .from: "იდან", .until: "ამდე", .`for`: "ისთვის",
    ]

    /// Stems confirmed by a native speaker (months). / დადასტურებული ფუძეები (თვეები).
    static let knownStems: [String: String] = [
        "დეკემბერი": "დეკემბრ",
        "თებერვალი": "თებერვლ",
        "იანვარი": "იანვრ",
        "ნოემბერი": "ნოემბრ",
        "ოქტომბერი": "ოქტომბრ",
        "სექტემბერი": "სექტემბრ",
    ]

    /// Adjectives before a noun (A1-A3). / ზედსართავები სახელის წინ (A1-A3).
    static let adjectiveChangingFinalLetter: Character = "ი"
    static let adjectiveForms: [KartuliNounForm: FormRule] = [
        .nominative: FormRule(.word, ""), .ergative: FormRule(.stem, "მა"), .dative: FormRule(.stem, ""),
        .genitive: FormRule(.word, ""), .instrumental: FormRule(.word, ""), .adverbial: FormRule(.stem, ""),
        .inside: FormRule(.stem, ""), .on: FormRule(.stem, ""), .at: FormRule(.stem, ""),
        .from: FormRule(.word, ""), .until: FormRule(.stem, ""), .`for`: FormRule(.word, ""),
    ]

    /// Stems for search (G8, S1-S4). / ფუძეები ძებნისთვის.
    static let formEndings: [String] = [
        "ისთვის", "სთვის", "იდან", "ამდე", "სთან", "თან", "დან", "მდე",
        "ში", "ზე", "ის", "ით", "თი", "ად", "მა", "დ",
        "მ", "ს", "ი",
    ]
    static let pluralMarker = "ებ"
    static let droppedFinalVowels: [String] = [
        "ა", "ე", "ი",
    ]
    static let minimumStemLength = 3
}
