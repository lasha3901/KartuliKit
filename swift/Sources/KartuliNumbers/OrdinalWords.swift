// Ordinal numbers: პირველი, მეორე, ოცდამეერთე, ას პირველი, მეათასე...
// რიგობითი რიცხვები: პირველი, მეორე, ოცდამეერთე, ას პირველი, მეათასე...
//
// Rules / წესები:
// - A round number gets მე- + stem + -ე: მეორე, მეოცე, მეასე, მეათასე.
//   მრგვალი რიცხვი: მე- + ფუძე + -ე: მეორე, მეოცე, მეასე, მეათასე.
// - Only the last word changes: ას პირველი, ათას ცხრაას ოთხმოცდამეხუთე.
//   იცვლება მხოლოდ ბოლო სიტყვა: ას პირველი, ათას ცხრაას ოთხმოცდამეხუთე.
// - After twenties with და, 1 is მეერთე: ოცდამეერთე. Standing alone (also after hundreds) it is პირველი.
//   ოცეულის შემდეგ (და-თი) 1 არის მეერთე: ოცდამეერთე. ცალკე (ასეულის შემდეგაც) - პირველი.
// - A multiple of a thousand above one: მე- + full multiplier + ათასე: 2000 → მეორიათასე.
//   ათასის ჯერადი (ერთზე მეტი): მე- + სრული მამრავლი + ათასე: 2000 → მეორიათასე.

extension GeorgianNumerals {
    static func ordinal(_ n: Int) -> String {
        precondition(n >= 1 && n < 1_000_000_000_000_000)
        if n == 1 { return "პირველი" }
        for (value, stem) in scales where n >= value {
            let count = n / value, rest = n % value
            if rest == 0 {
                return count == 1 ? "მე" + stem + "ე" : "მე" + words(count) + stem + "ე"
            }
            let head = count == 1 ? stem : words(count) + " " + stem
            return head + " " + ordinal(rest)
        }
        if n >= 100 {
            let stem = hundredsStems[n / 100 - 1], rest = n % 100
            return rest == 0 ? "მე" + stem + "ე" : stem + " " + ordinal(rest)
        }
        if n >= 20 {
            let stem = twentiesStems[n / 20 - 1], rest = n % 20
            return rest == 0 ? "მე" + stem + "ე" : stem + "და" + simpleOrdinal(rest)
        }
        return simpleOrdinal(n)
    }

    /// მე- + stem + -ე for 1...19, with 1 → მეერთე. / მე- + ფუძე + -ე 1...19-ისთვის, 1 → მეერთე.
    static func simpleOrdinal(_ n: Int) -> String {
        var stem = basic[n]
        // Drop the final vowel: ორი → ორ, რვა → რვ, ცხრა → ცხრ.
        // ბოლო ხმოვანი იკვეცება: ორი → ორ, რვა → რვ, ცხრა → ცხრ.
        if stem.hasSuffix("ი") || stem.hasSuffix("ა") { stem.removeLast() }
        return "მე" + stem + "ე"
    }
}

extension BinaryInteger {
    /// The ordinal in Georgian words for 1 and above, otherwise `nil`.
    ///
    /// რიგობითი რიცხვი ქართული სიტყვებით (1-დან), სხვა შემთხვევაში `nil`.
    ///
    /// ```swift
    /// 1.kartuliOrdinalWords     // "პირველი"
    /// 21.kartuliOrdinalWords    // "ოცდამეერთე"
    /// 101.kartuliOrdinalWords   // "ას პირველი"
    /// 2000.kartuliOrdinalWords  // "მეორიათასე"
    /// ```
    public var kartuliOrdinalWords: String? {
        guard let n = Int(exactly: self), n >= 1, n <= kartuliWordsRange.upperBound else { return nil }
        return GeorgianNumerals.ordinal(n)
    }

    /// The short written ordinal: `1-ლი`, `მე-2`, `21-ე`.
    ///
    /// მოკლე რიგობითი: `1-ლი`, `მე-2`, `21-ე`.
    ///
    /// When the word starts with მე- the short form is `მე-N`; otherwise `N-ე`.
    /// თუ სიტყვა მე-თი იწყება, მოკლე ფორმაა `მე-N`, სხვა შემთხვევაში `N-ე`.
    public var kartuliOrdinalShort: String? {
        guard let n = Int(exactly: self), let words = kartuliOrdinalWords else { return nil }
        if n == 1 { return "1-ლი" }
        return words.hasPrefix("მე") ? "მე-\(n)" : "\(n)-ე"
    }
}
