// Georgian quotes and word count.
// ქართული ბრჭყალები და სიტყვების თვლა.
//
// Rules (Lasha, 2026-11-29) / წესები:
// - Georgian quotes are „ (U+201E) and “ (U+201C); nested quotes use the same pair.
//   ქართული ბრჭყალებია „ (U+201E) და “ (U+201C); ბრჭყალი ბრჭყალში იგივე წყვილით იწერება.
// - "…", “…” and «…» are fixed. '…' is left as it is.
//   "…", “…” და «…» სწორდება. '…' უცვლელი რჩება.
// - Quotes around text with no Georgian letters stay unchanged; mixed text gets Georgian quotes.
//   ბრჭყალები ტექსტის გარშემო, სადაც ქართული ასო არ არის, უცვლელია; შერეულ ტექსტს ქართული ბრჭყალი ეწერება.
// - Dashes, spacing and punctuation are left as they are: this is not a grammar tool.
//   ტირე, ჰარები და პუნქტუაცია უცვლელია: ეს გრამატიკის ინსტრუმენტი არ არის.

import KartuliCore

enum QuoteStyle: Equatable {
    case straight   // "…"
    case curly      // “…”
    case angle      // «…»
    case georgian   // „…“
}

struct QuoteScan {
    var issues: [KartuliTypographyIssue] = []
    /// Character offset → replacement. / პოზიცია → ჩანაცვლება.
    var replacements: [Int: Character] = [:]

    init(_ characters: [Character]) {
        var stack: [(style: QuoteStyle, offset: Int)] = []
        for (offset, character) in characters.enumerated() {
            switch character {
            case "\"":
                if stack.last?.style == .straight {
                    close(stack.removeLast(), at: offset, in: characters)
                } else {
                    stack.append((.straight, offset))
                }
            case "\u{201E}":  // „
                stack.append((.georgian, offset))
            case "\u{201C}":  // “ closes „, otherwise opens “…”
                if stack.last?.style == .georgian {
                    stack.removeLast()
                } else {
                    stack.append((.curly, offset))
                }
            case "\u{201D}":  // ”
                if stack.last?.style == .curly {
                    close(stack.removeLast(), at: offset, in: characters)
                } else {
                    unbalanced(at: offset, character)
                }
            case "\u{00AB}":  // «
                stack.append((.angle, offset))
            case "\u{00BB}":  // »
                if stack.last?.style == .angle {
                    close(stack.removeLast(), at: offset, in: characters)
                } else {
                    unbalanced(at: offset, character)
                }
            default:
                break
            }
        }
        for open in stack {
            unbalanced(at: open.offset, characters[open.offset])
        }
        issues.sort { $0.offset < $1.offset }
    }

    private mutating func close(_ open: (style: QuoteStyle, offset: Int), at offset: Int, in characters: [Character]) {
        let content = String(characters[(open.offset + 1)..<offset])
        guard content.containsGeorgian else { return }
        replacements[open.offset] = GeorgianQuotes.open
        replacements[offset] = GeorgianQuotes.close
        issues.append(KartuliTypographyIssue(kind: .nonGeorgianQuotes, offset: open.offset,
                                      found: characters[open.offset], suggestion: GeorgianQuotes.open))
        issues.append(KartuliTypographyIssue(kind: .nonGeorgianQuotes, offset: offset,
                                      found: characters[offset], suggestion: GeorgianQuotes.close))
    }

    private mutating func unbalanced(at offset: Int, _ character: Character) {
        issues.append(KartuliTypographyIssue(kind: .unbalancedQuote, offset: offset, found: character, suggestion: nil))
    }
}

extension StringProtocol {
    /// Wraps the text in Georgian quotes. / ტექსტს ქართულ ბრჭყალებში სვამს.
    ///
    /// ```swift
    /// "თბილისი".kartuliQuoted()  // "„თბილისი“"
    /// ```
    ///
    /// - Returns: The text between „ and “. / ტექსტი „ და “ ბრჭყალებს შორის.
    public func kartuliQuoted() -> String {
        String(GeorgianQuotes.open) + String(self) + String(GeorgianQuotes.close)
    }

    /// All Georgian quote issues in the string.
    ///
    /// სტრიქონში ბრჭყალების ყველა ქართული შეცდომა.
    ///
    /// ```swift
    /// "ფილმი \"მამა\"".kartuliTypographyIssues.map(\.kind)
    /// // [.nonGeorgianQuotes, .nonGeorgianQuotes]
    /// ```
    public var kartuliTypographyIssues: [KartuliTypographyIssue] {
        let issues = QuoteScan(Array(self)).issues
        // Unbalanced quotes matter only in Georgian strings. / წყვილის გარეშე ბრჭყალი მხოლოდ ქართულ სტრიქონში.
        return containsGeorgian ? issues : issues.filter { $0.kind != .unbalancedQuote }
    }

    /// Fixes Georgian typography: quotes. Dashes, spacing and punctuation are left as they are.
    ///
    /// ასწორებს ქართულ ტიპოგრაფიას: ბრჭყალებს. ტირე, ჰარები და პუნქტუაცია უცვლელია.
    ///
    /// ```swift
    /// "ფილმი \"ჯარისკაცის მამა\"".kartuliTypographyFixed()    // "ფილმი „ჯარისკაცის მამა“"
    /// "ღილაკი \"Save\"".kartuliTypographyFixed()             // unchanged / უცვლელი
    /// "თბილისი — დედაქალაქი".kartuliTypographyFixed()        // unchanged / უცვლელი
    /// ```
    ///
    /// - Parameter options: The fixes to apply. Default ``KartuliTypographyOptions/default``.
    ///   შესასრულებელი გასწორებები. ნაგულისხმევად ``KartuliTypographyOptions/default``.
    /// - Returns: The fixed string. / გასწორებული სტრიქონი.
    public func kartuliTypographyFixed(_ options: KartuliTypographyOptions = .default) -> String {
        let characters = Array(self)
        let quotes = options.contains(.quotes) ? QuoteScan(characters).replacements : [:]
        var result = ""
        result.reserveCapacity(utf8.count)
        for (offset, character) in characters.enumerated() {
            result.append(quotes[offset] ?? character)
        }
        return result
    }

    /// The number of words, counted as in English: words are separated by whitespace, a hyphen does not split
    /// a word, and a number written in digits is one word. Tokens without letters or digits (`-`, `₾`) do not count.
    ///
    /// სიტყვების რაოდენობა, როგორც ინგლისურში: სიტყვებს ჰარი ყოფს, დეფისი სიტყვას არ ყოფს, ციფრებით
    /// დაწერილი რიცხვი ერთი სიტყვაა. ნაწილები ასოებისა და ციფრების გარეშე (`-`, `₾`) არ ითვლება.
    ///
    /// ```swift
    /// "iPhone-ის ეკრანი 6.1 დიუმია".kartuliWordCount   // 4
    /// "ფასი: 25 ₾ - ფასდაკლებით".kartuliWordCount        // 3
    /// ```
    public var kartuliWordCount: Int {
        split(whereSeparator: \.isWhitespace)
            .filter { $0.contains(where: { $0.isLetter || $0.isNumber }) }
            .count
    }
}

/// The Georgian quote pair. / ქართული ბრჭყალების წყვილი.
///
/// `open` and `close`: SharedRules.generated.swift, from `rules/data/typography/quotes.json`.
/// `open` და `close`: SharedRules.generated.swift, `rules/data/typography/quotes.json`-იდან.
enum GeorgianQuotes {}
