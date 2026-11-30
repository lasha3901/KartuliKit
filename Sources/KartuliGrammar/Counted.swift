// Number + noun: „5 ფაილი“, „5 ფაილში“, „ხუთ ფაილში“.
// რიცხვი + სახელი: „5 ფაილი“, „5 ფაილში“, „ხუთ ფაილში“.

import KartuliNumbers

extension BinaryInteger {
    /// The number with a noun. The noun stays singular after a number (5 ფაილი).
    /// With `inWords`, the number word agrees with the form: „ხუთ ფაილში“, „ხუთი ფაილის“.
    ///
    /// რიცხვი სახელით. რიცხვის შემდეგ სახელი მხოლობითშია (5 ფაილი). `inWords`-ით რიცხვი ფორმას ეთანხმება:
    /// „ხუთ ფაილში“, „ხუთი ფაილის“.
    ///
    /// ```swift
    /// 5.kartuliCounted(KartuliNoun("ფაილი"))                          // "5 ფაილი"
    /// 5.kartuliCounted(KartuliNoun("ფაილი"), .inside)                 // "5 ფაილში"
    /// 5.kartuliCounted(KartuliNoun("ფაილი"), .inside, inWords: true)  // "ხუთ ფაილში"
    /// ```
    public func kartuliCounted(_ noun: KartuliNoun, _ form: KartuliNounForm = .nominative, inWords: Bool = false) -> String {
        let nounForm = noun.form(form)
        guard inWords, let words = Int(exactly: self)?.kartuliWords else { return "\(self) \(nounForm)" }
        return Self.agreeing(words, with: form) + " " + nounForm
    }

    /// A number word before a noun ends like an adjective: a final ი drops in the dative, the adverbial and
    /// the postpositions built on them, and becomes -მა in the ergative. Words ending in ა (რვა) stay.
    /// რიცხვითი სახელი არსებითის წინ ზედსართავივით იცვლება: ბოლო ი იკვეცება მიცემითში, ვითარებითში და
    /// მათზე აგებულ თანდებულებში, მოთხრობითში კი -მა ემატება. ა-ზე დაბოლოებული (რვა) არ იცვლება.
    static func agreeing(_ words: String, with form: KartuliNounForm) -> String {
        guard words.hasSuffix("ი") else { return words }
        let stem = String(words.dropLast())
        switch form {
        case .nominative, .genitive, .instrumental, .from, .for: return words
        case .ergative: return stem + "მა"
        case .dative, .adverbial, .inside, .on, .at, .until: return stem
        }
    }
}
