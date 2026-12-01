// Generated from rules/data/dictionary/informal-letters.json by swift/Tools/RulesGenerator.
// Do not edit: change the JSON and run `swift run --package-path swift/Tools/RulesGenerator rules-generator`.
// გენერირებულია swift/Tools/RulesGenerator-ით. არ შეცვალო: შეცვალე JSON და გაუშვი ზემოთ მოცემული ბრძანება.

extension InformalLetters {
    /// Multi-letter units, matched case-insensitively. / რამდენიმეასოიანი ერთეულები, რეგისტრის გარეშე.
    static let units: [String: [String]] = [
        "ch": ["ჩ", "ჭ"], "dj": ["ჯ"], "dz": ["ძ"], "gh": ["ღ"],
        "kh": ["ხ"], "sh": ["შ"], "tch": ["ჭ"], "ts": ["ც", "წ"],
        "zh": ["ჟ"],
    ]

    /// One typed character, exact first, then lowercase. / ერთი სიმბოლო, ჯერ ზუსტად, მერე lowercase.
    static let singles: [Character: [String]] = [
        "C": ["ჩ", "ჭ", "ც", "წ"], "J": ["ჟ", "ჯ"], "R": ["ღ", "რ"], "S": ["შ", "ს"],
        "T": ["თ", "ტ"], "W": ["ჭ", "ჩ", "წ", "ც"], "Z": ["ძ", "ზ"], "a": ["ა"],
        "b": ["ბ"], "c": ["ც", "წ"], "d": ["დ"], "e": ["ე"],
        "f": ["ფ", "პ"], "g": ["გ", "ღ"], "h": ["ჰ"], "i": ["ი"],
        "j": ["ჯ"], "k": ["ქ", "კ"], "l": ["ლ"], "m": ["მ"],
        "n": ["ნ"], "o": ["ო"], "p": ["პ", "ფ"], "q": ["ყ", "ქ", "კ"],
        "r": ["რ"], "s": ["ს"], "t": ["თ", "ტ"], "u": ["უ"],
        "v": ["ვ"], "w": ["წ", "ც", "ჭ", "ჩ"], "x": ["ხ"], "y": ["ყ"],
        "z": ["ზ"],
    ]
}
