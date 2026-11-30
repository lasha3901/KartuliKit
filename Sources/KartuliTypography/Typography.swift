// Georgian quotes and dashes.
// ქართული ბრჭყალები და ტირე.
//
// Rules (Lasha, 2026-11-29) / წესები:
// - Georgian quotes are „ (U+201E) and “ (U+201C); nested quotes use the same pair.
//   ქართული ბრჭყალებია „ (U+201E) და “ (U+201C); ბრჭყალი ბრჭყალში იგივე წყვილით იწერება.
// - "…", “…” and «…» are fixed. '…' is left as it is.
//   "…", “…” და «…» სწორდება. '…' უცვლელი რჩება.
// - Quotes around text with no Georgian letters stay unchanged; mixed text gets Georgian quotes.
//   ბრჭყალები ტექსტის გარშემო, სადაც ქართული ასო არ არის, უცვლელია; შერეულ ტექსტს ქართული ბრჭყალი ეწერება.
// - Georgian text uses a hyphen, not an em dash. Spacing is not changed: this is not a grammar tool.
//   ქართულში იწერება დეფისი და არა em dash. ჰარებს არ ვცვლით: ეს გრამატიკის ინსტრუმენტი არ არის.

import KartuliCore

enum QuoteStyle: Equatable {
    case straight   // "…"
    case curly      // “…”
    case angle      // «…»
    case georgian   // „…“
}

struct QuoteScan {
    var issues: [TypographyIssue] = []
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
        replacements[open.offset] = "\u{201E}"
        replacements[offset] = "\u{201C}"
        issues.append(TypographyIssue(kind: .nonGeorgianQuotes, offset: open.offset,
                                      found: characters[open.offset], suggestion: "\u{201E}"))
        issues.append(TypographyIssue(kind: .nonGeorgianQuotes, offset: offset,
                                      found: characters[offset], suggestion: "\u{201C}"))
    }

    private mutating func unbalanced(at offset: Int, _ character: Character) {
        issues.append(TypographyIssue(kind: .unbalancedQuote, offset: offset, found: character, suggestion: nil))
    }
}

extension StringProtocol {
    /// Wraps the text in Georgian quotes. / ტექსტს ქართულ ბრჭყალებში სვამს.
    ///
    /// ```swift
    /// "თბილისი".kartuliQuoted()  // "„თბილისი“"
    /// ```
    public func kartuliQuoted() -> String {
        "\u{201E}" + self + "\u{201C}"
    }

    /// All Georgian typography issues in the string: quotes and dashes.
    ///
    /// სტრიქონის ყველა ქართული ტიპოგრაფიული შეცდომა: ბრჭყალები და ტირე.
    ///
    /// ```swift
    /// "ფილმი \"მამა\" — 1964".kartuliTypographyIssues.map(\.kind)
    /// // [.nonGeorgianQuotes, .nonGeorgianQuotes, .emDash]
    /// ```
    public var kartuliTypographyIssues: [TypographyIssue] {
        let characters = Array(self)
        var issues = QuoteScan(characters).issues
        guard containsGeorgian else { return issues.filter { $0.kind != .unbalancedQuote } }
        for (offset, character) in characters.enumerated() {
            switch character {
            case "\u{2014}": issues.append(TypographyIssue(kind: .emDash, offset: offset, found: character, suggestion: "-"))
            case "\u{2013}": issues.append(TypographyIssue(kind: .enDash, offset: offset, found: character, suggestion: "-"))
            default: break
            }
        }
        return issues.sorted { $0.offset < $1.offset }
    }

    /// Fixes Georgian typography. Dashes are fixed only in strings that contain Georgian.
    ///
    /// ასწორებს ქართულ ტიპოგრაფიას. ტირე მხოლოდ იმ სტრიქონებში სწორდება, სადაც ქართული ტექსტია.
    ///
    /// ```swift
    /// "ფილმი \"ჯარისკაცის მამა\"".kartuliTypographyFixed()    // "ფილმი „ჯარისკაცის მამა“"
    /// "ღილაკი \"Save\"".kartuliTypographyFixed()             // unchanged / უცვლელი
    /// "თბილისი — დედაქალაქი".kartuliTypographyFixed()        // "თბილისი - დედაქალაქი"
    /// ```
    public func kartuliTypographyFixed(_ options: TypographyOptions = .default) -> String {
        let characters = Array(self)
        let quotes = options.contains(.quotes) ? QuoteScan(characters).replacements : [:]
        let fixDashes = containsGeorgian
        var result = ""
        result.reserveCapacity(utf8.count)
        for (offset, character) in characters.enumerated() {
            if let replacement = quotes[offset] {
                result.append(replacement)
            } else if fixDashes, character == "\u{2014}", options.contains(.emDash) {
                result.append("-")
            } else if fixDashes, character == "\u{2013}", options.contains(.enDash) {
                result.append("-")
            } else {
                result.append(character)
            }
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
