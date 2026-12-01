// Typography issues: what is wrong, where, and what to write instead.
// ტიპოგრაფიული შეცდომები: რა არის არასწორი, სად, და რა უნდა ეწეროს.

/// One typography issue in a string. `kartuli-lint` reports these.
///
/// ერთი ტიპოგრაფიული შეცდომა სტრიქონში. ამას `kartuli-lint` აჩვენებს.
public struct KartuliTypographyIssue: Sendable, Hashable {
    /// The kind of issue. / შეცდომის სახე.
    public enum Kind: Sendable, Hashable, CaseIterable {
        /// Straight `"`, curly `“ ”` or angle `« »` quotes around Georgian text.
        /// სწორი `"`, მრუდე `“ ”` ან კუთხოვანი `« »` ბრჭყალები ქართული ტექსტის გარშემო.
        case nonGeorgianQuotes
        /// A quote without its pair. / ბრჭყალი წყვილის გარეშე.
        case unbalancedQuote
    }

    /// The kind of issue. / შეცდომის სახე.
    public let kind: Kind
    /// The offset of the character in the string, counted in `Character`s.
    /// სიმბოლოს პოზიცია სტრიქონში, `Character`-ებში დათვლილი.
    public let offset: Int
    /// The character found. / ნაპოვნი სიმბოლო.
    public let found: Character
    /// What to write instead, or `nil` when there is no automatic fix (for example an unbalanced quote).
    /// რა უნდა ეწეროს, ან `nil`, როცა ავტომატური გასწორება არ არის (მაგალითად წყვილის გარეშე ბრჭყალი).
    public let suggestion: Character?

    public init(kind: Kind, offset: Int, found: Character, suggestion: Character?) {
        self.kind = kind
        self.offset = offset
        self.found = found
        self.suggestion = suggestion
    }
}

/// Which fixes ``Swift/StringProtocol/kartuliTypographyFixed(_:)`` applies.
///
/// რომელ გასწორებებს ასრულებს ``Swift/StringProtocol/kartuliTypographyFixed(_:)``.
public struct KartuliTypographyOptions: OptionSet, Sendable, Hashable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }

    /// "…", “…”, «…» around Georgian text → „…“. / ქართული ტექსტის ბრჭყალები → „…“.
    public static let quotes = KartuliTypographyOptions(rawValue: 1 << 0)

    /// All fixes. / ყველა გასწორება.
    public static let `default`: KartuliTypographyOptions = [.quotes]
}
