// Number + noun: „5 ფაილი“, „5 ფაილში“, „ხუთ ფაილში“.
// რიცხვი + სახელი: „5 ფაილი“, „5 ფაილში“, „ხუთ ფაილში“.

import KartuliNumbers

extension BinaryInteger {
    /// The number with a noun. The noun stays singular after a number (5 ფაილი).
    /// With `numbers: .words`, the number word agrees with the form: „ხუთ ფაილში“, „ხუთი ფაილის“.
    ///
    /// რიცხვი სახელით. რიცხვის შემდეგ სახელი მხოლობითშია (5 ფაილი). `numbers: .words`-ით რიცხვი ფორმას ეთანხმება:
    /// „ხუთ ფაილში“, „ხუთი ფაილის“.
    ///
    /// ```swift
    /// 5.kartuliCounted(KartuliNoun("ფაილი"))                          // "5 ფაილი"
    /// 5.kartuliCounted(KartuliNoun("ფაილი"), .inside)                 // "5 ფაილში"
    /// 5.kartuliCounted(KartuliNoun("ფაილი"), .inside, numbers: .words)  // "ხუთ ფაილში"
    /// ```
    ///
    /// - Parameters:
    ///   - noun: The noun, singular. / სახელი, მხოლობითში.
    ///   - form: The form of the phrase. Default ``KartuliNounForm/nominative``. / ფრაზის ფორმა.
    ///   - numbers: Digits („5 ფაილში“) or words („ხუთ ფაილში“). Default `.digits`. / ციფრები ან სიტყვები.
    /// - Returns: The phrase. / ფრაზა.
    public func kartuliCounted(_ noun: KartuliNoun, _ form: KartuliNounForm = .nominative, numbers: KartuliNumberStyle = .digits) -> String {
        let nounForm = noun.form(form)
        guard numbers == .words, let words = Int(exactly: self)?.kartuliWords else { return "\(self) \(nounForm)" }
        return Self.agreeing(words, with: form) + " " + nounForm
    }

    /// A number word before a noun ends like an adjective (`kartuliAdjective(_:)`):
    /// „ხუთ ფაილში“, „ხუთმა ფაილმა“, „რვა ფაილში“.
    /// რიცხვითი სახელი არსებითის წინ ზედსართავივით იცვლება: „ხუთ ფაილში“, „ხუთმა ფაილმა“, „რვა ფაილში“.
    static func agreeing(_ words: String, with form: KartuliNounForm) -> String {
        words.kartuliAdjective(form)
    }
}
