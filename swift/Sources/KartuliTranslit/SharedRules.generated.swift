// Generated from rules/data/translit/romanization.json, rules/data/translit/keyboard-georgian-qwerty.json by swift/Tools/RulesGenerator.
// Do not edit: change the JSON and run `swift run --package-path swift/Tools/RulesGenerator rules-generator`.
// გენერირებულია swift/Tools/RulesGenerator-ით. არ შეცვალო: შეცვალე JSON და გაუშვი ზემოთ მოცემული ბრძანება.

extension KartuliRomanization {
    /// The 33 letters of the modern alphabet. / თანამედროვე ანბანის 33 ასო.
    static let table: [Unicode.Scalar: Entry] = [
        "ა": Entry(latin: "a", isEjective: false),
        "ბ": Entry(latin: "b", isEjective: false),
        "გ": Entry(latin: "g", isEjective: false),
        "დ": Entry(latin: "d", isEjective: false),
        "ე": Entry(latin: "e", isEjective: false),
        "ვ": Entry(latin: "v", isEjective: false),
        "ზ": Entry(latin: "z", isEjective: false),
        "თ": Entry(latin: "t", isEjective: false),
        "ი": Entry(latin: "i", isEjective: false),
        "კ": Entry(latin: "k", isEjective: true),
        "ლ": Entry(latin: "l", isEjective: false),
        "მ": Entry(latin: "m", isEjective: false),
        "ნ": Entry(latin: "n", isEjective: false),
        "ო": Entry(latin: "o", isEjective: false),
        "პ": Entry(latin: "p", isEjective: true),
        "ჟ": Entry(latin: "zh", isEjective: false),
        "რ": Entry(latin: "r", isEjective: false),
        "ს": Entry(latin: "s", isEjective: false),
        "ტ": Entry(latin: "t", isEjective: true),
        "უ": Entry(latin: "u", isEjective: false),
        "ფ": Entry(latin: "p", isEjective: false),
        "ქ": Entry(latin: "k", isEjective: false),
        "ღ": Entry(latin: "gh", isEjective: false),
        "ყ": Entry(latin: "q", isEjective: true),
        "შ": Entry(latin: "sh", isEjective: false),
        "ჩ": Entry(latin: "ch", isEjective: false),
        "ც": Entry(latin: "ts", isEjective: false),
        "ძ": Entry(latin: "dz", isEjective: false),
        "წ": Entry(latin: "ts", isEjective: true),
        "ჭ": Entry(latin: "ch", isEjective: true),
        "ხ": Entry(latin: "kh", isEjective: false),
        "ჯ": Entry(latin: "j", isEjective: false),
        "ჰ": Entry(latin: "h", isEjective: false),
    ]

    /// Archaic and extra letters, by pronunciation. ⚠️ Provisional.
    /// არქაული და დამატებითი ასოები, გამოთქმით. ⚠️ წინასწარია.
    static let archaic: [Unicode.Scalar: Entry] = [
        "ჱ": Entry(latin: "ey", isEjective: false),
        "ჲ": Entry(latin: "y", isEjective: false),
        "ჳ": Entry(latin: "w", isEjective: false),
        "ჴ": Entry(latin: "q", isEjective: false),
        "ჵ": Entry(latin: "o", isEjective: false),
        "ჶ": Entry(latin: "f", isEjective: false),
        "ჷ": Entry(latin: "e", isEjective: false),
        "ჸ": Entry(latin: "", isEjective: false),
        "ჹ": Entry(latin: "g", isEjective: false),
        "ჺ": Entry(latin: "", isEjective: false),
        "ჽ": Entry(latin: "", isEjective: false),
        "ჾ": Entry(latin: "", isEjective: false),
        "ჿ": Entry(latin: "", isEjective: false),
        "ჼ": Entry(latin: "n", isEjective: false),
    ]
}

extension KeyboardLayout {
    /// Unshifted keys. / კლავიშები Shift-ის გარეშე.
    static let unshifted: [Character: Character] = [
        "a": "ა", "b": "ბ", "c": "ც", "d": "დ", "e": "ე", "f": "ფ", "g": "გ", "h": "ჰ",
        "i": "ი", "j": "ჯ", "k": "კ", "l": "ლ", "m": "მ", "n": "ნ", "o": "ო", "p": "პ",
        "q": "ქ", "r": "რ", "s": "ს", "t": "ტ", "u": "უ", "v": "ვ", "w": "წ", "x": "ხ",
        "y": "ყ", "z": "ზ",
    ]

    /// Keys that give a different letter with Shift. / კლავიშები, რომლებიც Shift-ით სხვა ასოს იძლევა.
    static let shifted: [Character: Character] = [
        "C": "ჩ", "J": "ჟ", "R": "ღ", "S": "შ", "T": "თ", "W": "ჭ", "Z": "ძ",
    ]
}
