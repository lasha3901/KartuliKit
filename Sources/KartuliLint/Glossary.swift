// Glossary: terms to avoid and the preferred term.
// გლოსარი: ასარიდებელი სიტყვები და სწორი ტერმინი.

import KartuliCore

/// One glossary rule: „don't write X, write Y“.
///
/// A pattern ending with `*` matches every word that starts with it, so `ავარი*` finds „ავარია“, „ავარიის“,
/// „ავარიაში“. Without `*` only the exact word matches. A pattern can have several words („App Store“).
/// Matching ignores Mtavruli vs Mkhedruli and Latin case. The linter only warns: building the right case form
/// of the replacement needs grammar rules (v0.4).
///
/// გლოსარის ერთი წესი: „არა X, არამედ Y“.
///
/// `*`-ით დასრულებული ნიმუში ყველა სიტყვას პოულობს, რომელიც მისით იწყება: `ავარი*` პოულობს „ავარია“,
/// „ავარიის“, „ავარიაში“. `*`-ის გარეშე მხოლოდ ზუსტ სიტყვას. ნიმუში შეიძლება რამდენიმე სიტყვა იყოს.
/// მთავრული და მხედრული, ლათინური დიდი და პატარა ასოები ერთნაირად ითვლება. lint მხოლოდ აფრთხილებს:
/// ჩანაცვლების სწორი ბრუნვის ფორმას გრამატიკის წესები სჭირდება (v0.4).
public struct GlossaryEntry: Sendable, Hashable {
    /// Patterns to avoid. / ასარიდებელი ნიმუშები.
    public var avoid: [String]
    /// The term to use instead. / რა უნდა ეწეროს.
    public var use: String
    /// An optional note shown with the warning. / არასავალდებულო შენიშვნა.
    public var note: String?

    /// Creates an entry with several patterns. / ქმნის ჩანაწერს რამდენიმე ნიმუშით.
    ///
    /// ```swift
    /// GlossaryEntry(avoid: ["დასეივებ*", "სეივ*"], use: "შენახვა")
    /// ```
    ///
    /// - Parameters:
    ///   - avoid: Patterns to avoid; `*` at the end matches the start of a word. / ასარიდებელი ნიმუშები; ბოლოში `*` სიტყვის დასაწყისს ემთხვევა.
    ///   - use: The term to use instead. / რა უნდა ეწეროს.
    ///   - note: An optional note shown with the warning. / არასავალდებულო შენიშვნა.
    public init(avoid: [String], use: String, note: String? = nil) {
        self.avoid = avoid
        self.use = use
        self.note = note
    }

    /// Creates an entry with one pattern. / ქმნის ჩანაწერს ერთი ნიმუშით.
    ///
    /// ```swift
    /// GlossaryEntry(avoid: "ავარი*", use: "საგზაო შემთხვევა")
    /// ```
    ///
    /// - Parameters:
    ///   - avoid: The pattern to avoid; `*` at the end matches the start of a word. / ასარიდებელი ნიმუში; ბოლოში `*` სიტყვის დასაწყისს ემთხვევა.
    ///   - use: The term to use instead. / რა უნდა ეწეროს.
    ///   - note: An optional note shown with the warning. / არასავალდებულო შენიშვნა.
    public init(avoid: String, use: String, note: String? = nil) {
        self.init(avoid: [avoid], use: use, note: note)
    }
}

/// A list of glossary entries.
///
/// გლოსარის ჩანაწერების სია.
public struct Glossary: Sendable, Hashable {
    /// The entries, in order. / ჩანაწერები, რიგით.
    public var entries: [GlossaryEntry]

    /// Creates a glossary. / ქმნის გლოსარს.
    ///
    /// - Parameter entries: The entries. Default none. / ჩანაწერები. ნაგულისხმევად არც ერთი.
    public init(_ entries: [GlossaryEntry] = []) {
        self.entries = entries
    }

    /// A small built-in glossary of very general, common pairs (anglicisms in app texts). Opt in with
    /// `"builtinGlossary": true`. Approved by a native speaker as a starting list.
    ///
    /// პატარა ჩაშენებული გლოსარი ძალიან ზოგადი, ხშირი წყვილებით (ინგლისურიდან შემოსული სიტყვები აპის
    /// ტექსტებში). ჩაირთვება `"builtinGlossary": true`-ით. საწყისი სია დადასტურებულია.
    public static let builtin = Glossary([
        GlossaryEntry(avoid: "დასეივებ*", use: "შენახვა"),
        GlossaryEntry(avoid: "დადილითებ*", use: "წაშლა"),
        GlossaryEntry(avoid: "დაქენსელებ*", use: "გაუქმება"),
        GlossaryEntry(avoid: "დაშეარებ*", use: "გაზიარება"),
        GlossaryEntry(avoid: "დალოგინებ*", use: "შესვლა"),
        GlossaryEntry(avoid: "დაუნლოად*", use: "ჩამოტვირთვა"),
        GlossaryEntry(avoid: "აფლოად*", use: "ატვირთვა"),
        GlossaryEntry(avoid: "აფდეით*", use: "განახლება"),
        GlossaryEntry(avoid: "სეთინგ*", use: "პარამეტრები"),
    ])

    /// One match of a glossary entry in a text. / გლოსარის ჩანაწერის ერთი დამთხვევა ტექსტში.
    public struct Match: Sendable, Hashable {
        /// The words found, as written in the text. / ნაპოვნი სიტყვები, როგორც ტექსტშია.
        public var found: String
        /// The entry that matched. / ჩანაწერი, რომელიც დაემთხვა.
        public var entry: GlossaryEntry
    }

    /// All matches in `text`, in text order.
    /// ყველა დამთხვევა `text`-ში, ტექსტის რიგით.
    ///
    /// ```swift
    /// Glossary.builtin.matches(in: "ფაილის დასეივება ვერ მოხერხდა").first?.entry.use  // "შენახვა"
    /// ```
    ///
    /// - Parameter text: The text to check. / შესამოწმებელი ტექსტი.
    /// - Returns: The matches; empty when the text is fine. / დამთხვევები; ცარიელი, თუ ტექსტი სწორია.
    public func matches(in text: String) -> [Match] {
        let words = Self.words(text)
        let keys = words.map { Self.key($0) }
        var result: [Match] = []
        for start in words.indices {
            for entry in entries {
                if entry.avoid.contains(where: { Self.matches(pattern: $0, keys: keys, at: start) }) {
                    let length = entry.avoid.compactMap { pattern -> Int? in
                        Self.matches(pattern: pattern, keys: keys, at: start) ? Self.words(pattern).count : nil
                    }.max() ?? 1
                    result.append(Match(found: words[start..<(start + length)].joined(separator: " "), entry: entry))
                }
            }
        }
        return result
    }

    private static func matches(pattern: String, keys: [String], at start: Int) -> Bool {
        let parts = words(pattern).map { key($0) }
        guard !parts.isEmpty, start + parts.count <= keys.count else { return false }
        for (offset, part) in parts.enumerated() {
            let word = keys[start + offset]
            if part.hasSuffix("*") {
                let prefix = part.dropLast()
                if prefix.isEmpty || !word.hasPrefix(prefix) { return false }
            } else if word != part {
                return false
            }
        }
        return true
    }

    /// Words: letters, digits, `-`, and a trailing `*` in patterns.
    private static func words(_ text: String) -> [String] {
        text.split { !($0.isLetter || $0.isNumber || $0 == "-" || $0 == "*") }.map(String.init)
    }

    private static func key(_ word: String) -> String {
        word.lowercased()
    }
}
