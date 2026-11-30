// Adjectives before a noun (A1-A3): დიდ ფაილში, მწვანე ხეზე.
// ზედსართავი სახელის წინ (A1-A3): დიდ ფაილში, მწვანე ხეზე.

extension StringProtocol {
    /// This adjective (or number word) in the form it takes before a noun in `form`.
    ///
    /// A final ი drops in the dative, the adverbial and the postpositions built on them (-ში -ზე -თან -მდე),
    /// and becomes -მა in the ergative; other forms keep the word (A1). There is no syncope: „წითელი ვაშლის“.
    /// Adjectives ending in another vowel never change (A2): „მწვანე ხეს“, „მეორე ფაილში“. The plural does not
    /// change the adjective (A3): „დიდ ფაილებში“. Each word of a phrase is changed separately.
    ///
    /// ზედსართავი (ან რიცხვითი სახელი) იმ ფორმით, რომელსაც სახელის წინ იღებს `form`-ში.
    ///
    /// ბოლო ი იკვეცება მიცემითში, ვითარებითში და მათზე აგებულ თანდებულებში (-ში -ზე -თან -მდე),
    /// მოთხრობითში კი -მა ხდება; სხვა ფორმებში სიტყვა არ იცვლება (A1). კვეცა არ ხდება: „წითელი ვაშლის“.
    /// სხვა ხმოვანზე დაბოლოებული ზედსართავი არასდროს იცვლება (A2): „მწვანე ხეს“, „მეორე ფაილში“.
    /// მრავლობითი ზედსართავს არ ცვლის (A3): „დიდ ფაილებში“. ფრაზის ყოველი სიტყვა ცალკე იცვლება.
    ///
    /// ```swift
    /// "დიდი".kartuliAdjective(.inside)    // "დიდ"
    /// "დიდი".kartuliAdjective(.ergative)  // "დიდმა"
    /// "დიდი".kartuliAdjective(.genitive)  // "დიდი"
    /// "მწვანე".kartuliAdjective(.inside)  // "მწვანე"
    /// ```
    public func kartuliAdjective(_ form: KartuliNounForm) -> String {
        guard last == "ი" else { return String(self) }
        let stem = String(dropLast())
        switch form {
        case .nominative, .genitive, .instrumental, .from, .for: return String(self)
        case .ergative: return stem + "მა"
        case .dative, .adverbial, .inside, .on, .at, .until: return stem
        }
    }
}
