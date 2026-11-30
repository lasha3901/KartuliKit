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

    public init(_ word: String, syncopatedStem: String? = nil, adjectives: [String] = []) {
        self.word = word
        self.syncopatedStem = syncopatedStem ?? KartuliNoun.knownStems[word]
        self.adjectives = adjectives
    }

    /// The noun in `form`, with its adjectives: „დიდ ფაილში“. / სახელი `form` ფორმაში, ზედსართავებით.
    public func form(_ form: KartuliNounForm) -> String {
        let noun = nounForm(form)
        guard !adjectives.isEmpty else { return noun }
        return (adjectives.map { $0.kartuliAdjective(form) } + [noun]).joined(separator: " ")
    }

    /// The noun alone in `form`. / მხოლოდ სახელი `form` ფორმაში.
    private func nounForm(_ form: KartuliNounForm) -> String {
        guard let last = word.last else { return word }
        switch last {
        case "ი":
            let stem = String(word.dropLast())
            let vowelStem = syncopatedStem ?? stem
            switch form {
            case .nominative: return word
            case .ergative: return stem + "მა"
            case .dative: return stem + "ს"
            case .genitive: return vowelStem + "ის"
            case .instrumental: return vowelStem + "ით"
            case .adverbial: return vowelStem + "ად"
            case .inside: return stem + "ში"
            case .on: return stem + "ზე"
            case .at: return stem + "თან"
            case .from: return vowelStem + "იდან"
            case .until: return vowelStem + "ამდე"
            case .for: return vowelStem + "ისთვის"
            }
        case "ა", "ე":
            // ა and ე drop before ის, ით, იდან, ისთვის: მანქანის, ხის.
            // ა და ე იკვეცება ის, ით, იდან, ისთვის-ის წინ: მანქანის, ხის.
            let cut = syncopatedStem ?? String(word.dropLast())
            switch form {
            case .nominative: return word
            case .ergative: return word + "მ"
            case .dative: return word + "ს"
            case .genitive: return cut + "ის"
            case .instrumental: return cut + "ით"
            case .adverbial: return word + "დ"
            case .inside: return word + "ში"
            case .on: return word + "ზე"
            case .at: return word + "სთან"
            case .from: return cut + "იდან"
            case .until: return word + "მდე"
            case .for: return cut + "ისთვის"
            }
        case "ო", "უ":
            switch form {
            case .nominative: return word
            case .ergative: return word + "მ"
            case .dative, .genitive: return word + "ს"
            case .instrumental: return word + "თი"
            case .adverbial: return word + "დ"
            case .inside: return word + "ში"
            case .on: return word + "ზე"
            case .at: return word + "სთან"
            case .from: return word + "დან"
            case .until: return word + "მდე"
            case .for: return word + "სთვის"
            }
        default:
            // Not a Georgian vowel at the end (a brand, a number): attach with a hyphen.
            // ბოლოში ქართული ხმოვანი არ არის (ბრენდი, რიცხვი): დეფისით მიებმება.
            return word.kartuliAttached(form)
        }
    }

    /// The plural with -ები, as a noun that can be declined again: ფაილები, ფაილებში.
    /// Adjectives stay singular (A3): „დიდი ფაილები“.
    /// მრავლობითი -ები-თი, როგორც სახელი, რომელიც ისევ იბრუნვის: ფაილები, ფაილებში.
    /// ზედსართავი მხოლობითში რჩება (A3): „დიდი ფაილები“.
    public var plural: KartuliNoun {
        guard let last = word.last else { return self }
        let pluralWord: String
        switch last {
        case "ი", "ა": pluralWord = (syncopatedStem ?? String(word.dropLast())) + "ები"
        case "ე", "ო", "უ": pluralWord = word + "ები"
        default: pluralWord = word + "-ები"
        }
        return KartuliNoun(pluralWord, adjectives: adjectives)
    }

    /// Stems confirmed by a native speaker (months). / დადასტურებული ფუძეები (თვეები).
    static let knownStems: [String: String] = [
        "იანვარი": "იანვრ",
        "თებერვალი": "თებერვლ",
        "სექტემბერი": "სექტემბრ",
        "ოქტომბერი": "ოქტომბრ",
        "ნოემბერი": "ნოემბრ",
        "დეკემბერი": "დეკემბრ",
    ]
}

extension StringProtocol {
    /// A Latin word, brand or number with a Georgian ending after a hyphen: „iPhone-ზე“, „5-ში“, „2026-ის“.
    /// ლათინური სიტყვა, ბრენდი ან რიცხვი ქართული დაბოლოებით დეფისის შემდეგ: „iPhone-ზე“, „5-ში“, „2026-ის“.
    public func kartuliAttached(_ form: KartuliNounForm) -> String {
        let ending: String
        switch form {
        case .nominative: return String(self)
        case .ergative: ending = "მა"
        case .dative: ending = "ს"
        case .genitive: ending = "ის"
        case .instrumental: ending = "ით"
        case .adverbial: ending = "ად"
        case .inside: ending = "ში"
        case .on: ending = "ზე"
        case .at: ending = "თან"
        case .from: ending = "იდან"
        case .until: ending = "ამდე"
        case .for: ending = "ისთვის"
        }
        return self + "-" + ending
    }
}
