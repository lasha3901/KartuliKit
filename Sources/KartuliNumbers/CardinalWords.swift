// Cardinal numbers in words. Georgian counts in twenties below 100.
// რაოდენობითი რიცხვები სიტყვებით. ქართული 100-მდე ოცობით ითვლის.
//
//   21 = ოც-და-ერთი (20 + 1), 35 = ოც-და-თხუთმეტი (20 + 15), 99 = ოთხმოც-და-ცხრამეტი (4·20 + 19)
//
// Before a following number the final ი is dropped: ასი → ას ერთი, ათასი → ათას ცხრაას...
// მომდევნო რიცხვის წინ ბოლო ი იკვეცება: ასი → ას ერთი, ათასი → ათას ცხრაას...

// Shared source for the tables: `rules/data/numbers/cardinal.json`; a test compares them.
// ცხრილების საერთო წყარო: `rules/data/numbers/cardinal.json`; ტესტი ადარებს.
enum GeorgianNumerals {
    /// 0...19
    static let basic = [
        "ნული", "ერთი", "ორი", "სამი", "ოთხი", "ხუთი", "ექვსი", "შვიდი", "რვა", "ცხრა",
        "ათი", "თერთმეტი", "თორმეტი", "ცამეტი", "თოთხმეტი", "თხუთმეტი", "თექვსმეტი", "ჩვიდმეტი", "თვრამეტი", "ცხრამეტი",
    ]
    /// Stems of 20, 40, 60, 80 (without the final ი). / 20, 40, 60, 80-ის ფუძეები (ბოლო ი-ს გარეშე).
    static let twentiesStems = ["ოც", "ორმოც", "სამოც", "ოთხმოც"]
    /// Stems of 100...900. / 100...900-ის ფუძეები.
    static let hundredsStems = ["ას", "ორას", "სამას", "ოთხას", "ხუთას", "ექვსას", "შვიდას", "რვაას", "ცხრაას"]
    /// Scale words, stems: thousand ... trillion. / თანრიგები, ფუძეები: ათასი, მილიონი, მილიარდი, ტრილიონი.
    static let scales: [(value: Int, stem: String)] = [
        (1_000_000_000_000, "ტრილიონ"), (1_000_000_000, "მილიარდ"), (1_000_000, "მილიონ"), (1_000, "ათას"),
    ]

    /// Words for 0...999 999 999 999 999. / სიტყვები 0...999 999 999 999 999-ისთვის.
    static func words(_ n: Int) -> String {
        precondition(n >= 0 && n < 1_000_000_000_000_000)
        if n < 1000 { return belowThousand(n) }
        for (value, stem) in scales where n >= value {
            let count = n / value, rest = n % value
            // "ათასი", "მილიონი" for one; "ორი ათასი" otherwise.
            // ერთისთვის „ათასი“, „მილიონი“; სხვა შემთხვევაში „ორი ათასი“.
            let head = count == 1 ? stem : words(count) + " " + stem
            return rest == 0 ? head + "ი" : head + " " + words(rest)
        }
        fatalError("unreachable")
    }

    static func belowThousand(_ n: Int) -> String {
        if n < 100 { return belowHundred(n) }
        let stem = hundredsStems[n / 100 - 1], rest = n % 100
        return rest == 0 ? stem + "ი" : stem + " " + belowHundred(rest)
    }

    static func belowHundred(_ n: Int) -> String {
        if n < 20 { return basic[n] }
        let stem = twentiesStems[n / 20 - 1], rest = n % 20
        return rest == 0 ? stem + "ი" : stem + "და" + basic[rest]
    }
}

extension BinaryInteger {
    /// The number in Georgian words, or `nil` outside ``kartuliWordsRange``.
    ///
    /// რიცხვი ქართული სიტყვებით, ან `nil` ``kartuliWordsRange``-ის გარეთ.
    ///
    /// ```swift
    /// 21.kartuliWords    // "ოცდაერთი"
    /// 1985.kartuliWords  // "ათას ცხრაას ოთხმოცდახუთი"
    /// (-5).kartuliWords  // "მინუს ხუთი"
    /// ```
    public var kartuliWords: String? {
        guard let n = Int(exactly: self), kartuliWordsRange.contains(n) else { return nil }
        return n < 0 ? "მინუს " + GeorgianNumerals.words(-n) : GeorgianNumerals.words(n)
    }
}
