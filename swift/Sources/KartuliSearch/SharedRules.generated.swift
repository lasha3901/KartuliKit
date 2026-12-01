// Generated from rules/data/search/query-letters.json, rules/data/search/scoring.json by swift/Tools/RulesGenerator.
// Do not edit: change the JSON and run `swift run --package-path swift/Tools/RulesGenerator rules-generator`.
// გენერირებულია swift/Tools/RulesGenerator-ით. არ შეცვალო: შეცვალე JSON და გაუშვი ზემოთ მოცემული ბრძანება.

extension SearchKeys {
    /// Latin digraphs, read as one sound. / ლათინური ორასოიანი ბგერები.
    static let digraphs: [String: [String]] = [
        "ch": ["ch"], "dj": ["j"], "dz": ["dz"], "gh": ["gh"],
        "kh": ["kh"], "sh": ["sh"], "ts": ["ts"], "zh": ["zh"],
    ]

    /// Alternatives for one typed character. / აკრეფილი ასოს ვარიანტები.
    static let singles: [Character: [String]] = [
        "C": ["ch", "ts"], "J": ["zh", "j"], "R": ["gh", "r"], "S": ["sh", "s"],
        "T": ["t"], "W": ["ch", "ts"], "Z": ["dz", "z"], "a": ["a"],
        "b": ["b"], "c": ["ts"], "d": ["d"], "e": ["e"],
        "f": ["p"], "g": ["g", "gh"], "h": ["h"], "i": ["i"],
        "j": ["j"], "k": ["k"], "l": ["l"], "m": ["m"],
        "n": ["n"], "o": ["o"], "p": ["p"], "q": ["q", "k"],
        "r": ["r"], "s": ["s"], "t": ["t"], "u": ["u"],
        "v": ["v"], "w": ["ts", "ch"], "x": ["kh"], "y": ["q"],
        "z": ["z"],
    ]

    /// The most variants built for one query word. / ერთი სიტყვის ვარიანტების მაქსიმუმი.
    static let maxVariants = 64
}

extension SearchScores {
    static let exact = 1.0
    static let prefix = 0.9
    static let wordForm = 0.85
    static let typo = (base: 0.8, step: 0.1)
    static let typoInPrefix = (base: 0.7, step: 0.1)
    /// Typos forgiven by `.automatic`, by query word length; the first row that fits.
    /// `.automatic`-ის ნაპატიები შეცდომები სიტყვის სიგრძით; პირველი შესაფერისი რიგი.
    static let automaticTypos: [(minLength: Int, typos: Int)] = [(8, 2), (4, 1), (0, 0)]
}
