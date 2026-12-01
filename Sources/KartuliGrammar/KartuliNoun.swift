// Noun forms: cases and postpositions, plural.
// არსებითი სახელის ფორმები: ბრუნვები და თანდებულები, მრავლობითი.

/// A form of a noun: a case or a postposition. The vocative is not included.
///
/// არსებითი სახელის ფორმა: ბრუნვა ან თანდებული. წოდებითი არ შედის.
public enum KartuliNounForm: Sendable, Hashable, CaseIterable {
    /// სახელობითი: ფაილი
    case nominative
    /// მოთხრობითი: ფაილმა
    case ergative
    /// მიცემითი: ფაილს
    case dative
    /// ნათესაობითი: ფაილის
    case genitive
    /// მოქმედებითი: ფაილით
    case instrumental
    /// ვითარებითი: ფაილად
    case adverbial
    /// -ში: ფაილში
    case inside
    /// -ზე: ფაილზე
    case on
    /// -თან: ფაილთან
    case at
    /// -დან: ფაილიდან
    case from
    /// -მდე: ფაილამდე
    case until
    /// -თვის: ფაილისთვის
    case `for`
}

/// A Georgian noun that can be put in a case or with a postposition.
///
/// The forms follow the noun's last letter (-ი, -ა, -ე, -ო, -უ). Stems that lose a vowel (ნოემბერი → ნოემბრის)
/// are never guessed: pass `syncopatedStem`, or use a word from the built-in list (months).
///
/// ქართული არსებითი სახელი ბრუნვებითა და თანდებულებით.
///
/// ფორმები სიტყვის ბოლო ასოზეა დამოკიდებული (-ი, -ა, -ე, -ო, -უ). ფუძის კვეცა (ნოემბერი → ნოემბრის)
/// არასდროს გამოიცნობა: მიუთითე `syncopatedStem`, ან გამოიყენე ჩაშენებული სიის სიტყვა (თვეები).
///
/// ```swift
/// KartuliNoun("ფაილი").form(.inside)                               // "ფაილში"
/// KartuliNoun("მანქანა").form(.genitive)                           // "მანქანის"
/// KartuliNoun("ნოემბერი").form(.genitive)                          // "ნოემბრის" (built-in list)
/// KartuliNoun("ფანჯარა", syncopatedStem: "ფანჯრ").form(.genitive)  // "ფანჯრის"
/// KartuliNoun("ფაილი").plural.form(.inside)                        // "ფაილებში"
/// KartuliNoun("ფაილი", adjectives: ["დიდი"]).form(.inside)         // "დიდ ფაილში"
/// ```
public struct KartuliNoun: Sendable, Hashable {
    /// The nominative form. / სახელობითი ფორმა.
    public let word: String
    /// The stem before endings that start with a vowel, when it loses a vowel (ნოემბრ).
    /// ფუძე ხმოვნით დაწყებული დაბოლოებების წინ, თუ ხმოვანი იკვეცება (ნოემბრ).
    public let syncopatedStem: String?
    /// Adjectives before the noun, in the nominative (დიდი, მწვანე). They agree with the form (A1-A3).
    /// ზედსართავები სახელის წინ, სახელობითში (დიდი, მწვანე). ფორმას ეთანხმებიან (A1-A3).
    public let adjectives: [String]

    /// Creates a noun. / ქმნის არსებით სახელს.
    ///
    /// - Parameters:
    ///   - word: The nominative form: ფაილი, მანქანა, ხე, რადიო. / სახელობითი ფორმა.
    ///   - syncopatedStem: The stem when the word loses a vowel (ფანჯარა → ფანჯრ). Leave it out for words that
    ///     keep their vowels and for the built-in months.
    ///     ფუძე, როცა სიტყვა ხმოვანს კარგავს (ფანჯარა → ფანჯრ). გამოტოვე, თუ ხმოვანი არ იკარგება, და თვეებისთვის.
    ///   - adjectives: Adjectives before the noun, in the nominative (დიდი, ახალი). / ზედსართავები სახელობითში.
    public init(_ word: String, syncopatedStem: String? = nil, adjectives: [String] = []) {
        self.word = word
        self.syncopatedStem = syncopatedStem ?? KartuliNoun.knownStems[word]
        self.adjectives = adjectives
    }

    /// The noun in `form`, with its adjectives: „დიდ ფაილში“. / სახელი `form` ფორმაში, ზედსართავებით.
    ///
    /// ```swift
    /// KartuliNoun("ფაილი").form(.ergative)            // "ფაილმა"
    /// KartuliNoun("ხე").form(.genitive)               // "ხის"
    /// KartuliNoun("რადიო").form(.from)                // "რადიოდან"
    /// KartuliNoun("ფაილი", adjectives: ["დიდი", "ახალი"]).form(.inside)  // "დიდ ახალ ფაილში"
    /// ```
    ///
    /// - Parameter form: A case or a postposition. / ბრუნვა ან თანდებული.
    /// - Returns: The words. / სიტყვები.
    public func form(_ form: KartuliNounForm) -> String {
        let noun = nounForm(form)
        guard !adjectives.isEmpty else { return noun }
        return (adjectives.map { $0.kartuliAdjective(form) } + [noun]).joined(separator: " ")
    }

    /// The noun alone in `form`. / მხოლოდ სახელი `form` ფორმაში.
    private func nounForm(_ form: KartuliNounForm) -> String {
        guard let last = word.last else { return word }
        guard let nounClass = NounTables.nounClass(endingWith: last) else {
            // Not a Georgian vowel at the end (a brand, a number): attach with a hyphen.
            // ბოლოში ქართული ხმოვანი არ არის (ბრენდი, რიცხვი): დეფისით მიებმება.
            return word.kartuliAttached(form)
        }
        return apply(nounClass.rule(for: form))
    }

    /// base + ending. / ფუძე + დაბოლოება.
    private func apply(_ rule: FormRule) -> String {
        switch rule.base {
        case .word: word + rule.ending
        case .stem: String(word.dropLast()) + rule.ending
        case .vowelStem: (syncopatedStem ?? String(word.dropLast())) + rule.ending
        }
    }

    /// The plural with -ები, as a noun that can be declined again: ფაილები, ფაილებში.
    /// Adjectives stay singular (A3): „დიდი ფაილები“.
    /// მრავლობითი -ები-თი, როგორც სახელი, რომელიც ისევ იბრუნვის: ფაილები, ფაილებში.
    /// ზედსართავი მხოლობითში რჩება (A3): „დიდი ფაილები“.
    public var plural: KartuliNoun {
        guard let last = word.last else { return self }
        let pluralWord = if let nounClass = NounTables.nounClass(endingWith: last) {
            apply(nounClass.plural)
        } else {
            word + NounTables.attachedSeparator + NounTables.attachedPlural
        }
        return KartuliNoun(pluralWord, adjectives: adjectives)
    }

    /// Stems confirmed by a native speaker (months). / დადასტურებული ფუძეები (თვეები).
    static var knownStems: [String: String] { NounTables.knownStems }
}

extension StringProtocol {
    /// A Latin word, brand or number with a Georgian ending after a hyphen: „iPhone-ზე“, „5-ში“, „2026-ის“.
    /// ლათინური სიტყვა, ბრენდი ან რიცხვი ქართული დაბოლოებით დეფისის შემდეგ: „iPhone-ზე“, „5-ში“, „2026-ის“.
    ///
    /// ```swift
    /// "iPhone".kartuliAttached(.on)      // "iPhone-ზე"
    /// "iPhone".kartuliAttached(.from)    // "iPhone-იდან"
    /// "1984".kartuliAttached(.genitive)  // "1984-ის"
    /// ```
    ///
    /// - Parameter form: A case or a postposition; the nominative adds nothing. / ბრუნვა ან თანდებული; სახელობითი არაფერს ამატებს.
    /// - Returns: The word with its ending. / სიტყვა დაბოლოებით.
    public func kartuliAttached(_ form: KartuliNounForm) -> String {
        let ending = NounTables.attachedEndings[form] ?? ""
        if ending.isEmpty { return String(self) }
        return self + NounTables.attachedSeparator + ending
    }
}
