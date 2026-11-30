// The reverse of noun forms: possible stems of a word form, for search (G8).
// სახელის ფორმების შებრუნება: სიტყვის ფორმის შესაძლო ფუძეები, ძებნისთვის (G8).

extension KartuliNoun {
    /// Endings of the noun forms (``KartuliNounForm``), longest first. The plural adds ებ before them.
    ///
    /// სახელის ფორმების დაბოლოებები (``KartuliNounForm``), გრძელიდან მოკლისკენ. მრავლობითი მათ წინ ებ-ს ამატებს.
    public static let formEndings: [String] = [
        "ისთვის", "სთვის", "იდან", "ამდე", "სთან", "თან", "დან", "მდე",
        "ში", "ზე", "ის", "ით", "თი", "ად", "მა", "დ", "მ", "ს", "ი",
    ]

    /// The plural marker before a case ending: ფაილ-ებ-ში. / მრავლობითის ნიშანი: ფაილ-ებ-ში.
    public static let pluralMarker = "ებ"

    /// Final vowels that some forms drop (ფაილი → ფაილს, მანქანა → მანქანის). ო and უ always stay (რადიოს).
    /// ბოლო ხმოვნები, რომლებიც ზოგ ფორმაში იკვეცება. ო და უ ყოველთვის რჩება (რადიოს).
    public static let droppedFinalVowels: [String] = ["ა", "ე", "ი"]

    /// Syncopated stem → full stem, from the built-in list (იანვრ → იანვარ).
    /// შეკვეცილი ფუძე → სრული ფუძე, ჩაშენებული სიიდან (იანვრ → იანვარ).
    public static let unsyncopatedStems: [String: String] = Dictionary(
        uniqueKeysWithValues: knownStems.map { ($0.value, String($0.key.dropLast())) }
    )

    /// The shortest stem used for search, in letters (S2). / ძებნის ფუძის მინიმალური სიგრძე (S2).
    public static let minimumStemLength = 3
}

extension StringProtocol {
    /// Possible noun stems of this word form, at least 3 letters long. Two forms of the same noun share a stem.
    ///
    /// The rules are only the confirmed ones (G1-G6): case and postposition endings, the plural -ებ-, the final
    /// vowel and the built-in syncopated stems. It can give more than one stem and can join different words with
    /// one stem (ბანკი, ბანკა): it is meant for search, not for dictionaries.
    ///
    /// ამ ფორმის შესაძლო ფუძეები, მინიმუმ 3 ასო. ერთი სახელის ორ ფორმას საერთო ფუძე აქვს.
    ///
    /// მხოლოდ დადასტურებული წესები (G1-G6): ბრუნვისა და თანდებულის დაბოლოებები, მრავლობითის -ებ-, ბოლო
    /// ხმოვანი და ჩაშენებული შეკვეცილი ფუძეები. შეიძლება რამდენიმე ფუძე მისცეს და სხვადასხვა სიტყვა ერთ
    /// ფუძეზე მოიყვანოს (ბანკი, ბანკა): ის ძებნისთვისაა და არა ლექსიკონისთვის.
    ///
    /// ```swift
    /// "თბილისში".kartuliNounStems.contains("თბილის")  // true
    /// "იანვრის".kartuliNounStems.contains("იანვარ")    // true
    /// "ფაილებში".kartuliNounStems.contains("ფაილ")     // true
    /// "ხეზე".kartuliNounStems.contains("ხე")          // false - shorter than 3 letters
    /// ```
    public var kartuliNounStems: Set<String> {
        NounStems.stems(
            of: String(self),
            endings: KartuliNoun.formEndings,
            pluralMarker: KartuliNoun.pluralMarker,
            finalVowels: KartuliNoun.droppedFinalVowels,
            unsyncopated: KartuliNoun.unsyncopatedStems,
            length: { $0.count }
        )
    }
}

/// The stemming steps, shared with search, which runs them on romanized keys.
/// ფუძის პოვნის ნაბიჯები; ძებნაც იყენებს რომანიზებულ გასაღებებზე.
public enum NounStems {
    /// Possible stems of `word` with the given endings (Georgian or romanized).
    /// `length` counts letters, so a romanized „sh“ can count as one.
    ///
    /// `word`-ის შესაძლო ფუძეები მოცემული დაბოლოებებით (ქართული ან რომანიზებული).
    /// `length` ასოებს ითვლის, რომ რომანიზებული „sh“ ერთ ასოდ ჩაითვალოს.
    public static func stems(
        of word: String,
        endings: [String],
        pluralMarker: String,
        finalVowels: [String],
        unsyncopated: [String: String],
        minimumLength: Int = KartuliNoun.minimumStemLength,
        length: (String) -> Int
    ) -> Set<String> {
        var bases: [String] = [word]
        for ending in endings where word.hasSuffix(ending) {
            bases.append(String(word.dropLast(ending.count)))
        }
        // The plural: ფაილებ(ში) → ფაილ. / მრავლობითი: ფაილებ(ში) → ფაილ.
        for base in bases where base.hasSuffix(pluralMarker) {
            bases.append(String(base.dropLast(pluralMarker.count)))
        }
        var result: Set<String> = []
        for base in bases {
            var candidates = [base]
            // The final vowel: მანქანა → მანქან, თბილისი → თბილის. / ბოლო ხმოვანი.
            for vowel in finalVowels where base.hasSuffix(vowel) {
                candidates.append(String(base.dropLast(vowel.count)))
            }
            for candidate in candidates {
                result.insert(unsyncopated[candidate] ?? candidate)
            }
        }
        return result.filter { length($0) >= minimumLength }
    }
}
