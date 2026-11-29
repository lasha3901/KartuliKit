// Official romanization of Georgian: the National System (2002).
// ქართულის ოფიციალური რომანიზაცია: ეროვნული სისტემა (2002).
//
// Adopted in February 2002 by the State Department of Geodesy and Cartography and the
// Institute of Linguistics; approved by Presidential Decree No. 109 (24 February 2011).
// Also used by BGN/PCGN since 2009.
//
// მიღებულია 2002 წლის თებერვალში (გეოდეზიისა და კარტოგრაფიის სახელმწიფო დეპარტამენტი და
// ენათმეცნიერების ინსტიტუტი); დამტკიცებულია პრეზიდენტის №109 ბრძანებულებით (2011 წლის 24 თებერვალი).
// 2009-დან იყენებს BGN/PCGN-იც.

import KartuliCore

/// Settings for ``Swift/StringProtocol/romanized(_:)``.
///
/// ``Swift/StringProtocol/romanized(_:)``-ის პარამეტრები.
public struct Romanization: Sendable, Hashable {
    /// How ejective consonants (კ პ ტ ყ წ ჭ) are marked.
    /// როგორ აღინიშნება მკვეთრი თანხმოვნები (კ პ ტ ყ წ ჭ).
    public enum EjectiveMark: Sendable, Hashable {
        /// `k'`, `ts'` with an ASCII apostrophe (U+0027), as in the published standard.
        /// `k'`, `ts'` ASCII აპოსტროფით (U+0027), როგორც გამოქვეყნებულ სტანდარტშია.
        case apostrophe
        /// `k’`, `ts’` with a typographic apostrophe (U+2019).
        /// `k’`, `ts’` ტიპოგრაფიული აპოსტროფით (U+2019).
        case typographicApostrophe
        /// No mark: `კ` and `ქ` both become `k`. The KartuliKit default, as on signs and in URLs.
        /// ნიშნის გარეშე: `კ` და `ქ` ორივე `k` ხდება. KartuliKit-ის ნაგულისხმევი, როგორც აბრებსა და URL-ებში.
        case none
    }

    /// How ejectives are marked. / მკვეთრების აღნიშვნა.
    public var ejectiveMark: EjectiveMark

    /// Creates settings. / ქმნის პარამეტრებს.
    public init(ejectiveMark: EjectiveMark = .none) {
        self.ejectiveMark = ejectiveMark
    }

    /// The National System (2002) without ejective marks. This is the default.
    /// ეროვნული სისტემა (2002) მკვეთრების აღნიშვნის გარეშე. ნაგულისხმევი.
    public static let national = Romanization(ejectiveMark: .none)

    /// The National System (2002) as published, with apostrophes for ejectives.
    /// ეროვნული სისტემა (2002), როგორც გამოქვეყნდა, მკვეთრებზე აპოსტროფით.
    public static let nationalWithApostrophes = Romanization(ejectiveMark: .apostrophe)

    /// The romanization of one Mkhedruli letter, or `nil` if the letter is not in the table.
    /// ერთი მხედრული ასოს რომანიზაცია, ან `nil`, თუ ასო ცხრილში არ არის.
    public func latin(for letter: Unicode.Scalar) -> String? {
        guard let entry = Self.table[letter] else { return nil }
        guard entry.isEjective else { return entry.latin }
        switch ejectiveMark {
        case .apostrophe: return entry.latin + "'"
        case .typographicApostrophe: return entry.latin + "\u{2019}"
        case .none: return entry.latin
        }
    }

    private struct Entry: Sendable, Hashable {
        let latin: String
        let isEjective: Bool
    }

    /// The 33 letters of the modern alphabet. / თანამედროვე ანბანის 33 ასო.
    ///
    /// Archaic letters (ჱ ჲ ჳ ჴ ჵ ჶ ჷ ჸ ჹ ჺ) are not part of the National System and are kept as they are.
    /// არქაული ასოები (ჱ ჲ ჳ ჴ ჵ ჶ ჷ ჸ ჹ ჺ) ეროვნულ სისტემაში არ შედის და უცვლელი რჩება.
    private static let table: [Unicode.Scalar: Entry] = [
        "ა": Entry(latin: "a", isEjective: false),
        "ბ": Entry(latin: "b", isEjective: false),
        "გ": Entry(latin: "g", isEjective: false),
        "დ": Entry(latin: "d", isEjective: false),
        "ე": Entry(latin: "e", isEjective: false),
        "ვ": Entry(latin: "v", isEjective: false),
        "ზ": Entry(latin: "z", isEjective: false),
        "თ": Entry(latin: "t", isEjective: false),
        "ი": Entry(latin: "i", isEjective: false),
        "კ": Entry(latin: "k", isEjective: true),
        "ლ": Entry(latin: "l", isEjective: false),
        "მ": Entry(latin: "m", isEjective: false),
        "ნ": Entry(latin: "n", isEjective: false),
        "ო": Entry(latin: "o", isEjective: false),
        "პ": Entry(latin: "p", isEjective: true),
        "ჟ": Entry(latin: "zh", isEjective: false),
        "რ": Entry(latin: "r", isEjective: false),
        "ს": Entry(latin: "s", isEjective: false),
        "ტ": Entry(latin: "t", isEjective: true),
        "უ": Entry(latin: "u", isEjective: false),
        "ფ": Entry(latin: "p", isEjective: false),
        "ქ": Entry(latin: "k", isEjective: false),
        "ღ": Entry(latin: "gh", isEjective: false),
        "ყ": Entry(latin: "q", isEjective: true),
        "შ": Entry(latin: "sh", isEjective: false),
        "ჩ": Entry(latin: "ch", isEjective: false),
        "ც": Entry(latin: "ts", isEjective: false),
        "ძ": Entry(latin: "dz", isEjective: false),
        "წ": Entry(latin: "ts", isEjective: true),
        "ჭ": Entry(latin: "ch", isEjective: true),
        "ხ": Entry(latin: "kh", isEjective: false),
        "ჯ": Entry(latin: "j", isEjective: false),
        "ჰ": Entry(latin: "h", isEjective: false),
    ]
}

extension StringProtocol {
    /// Romanizes Georgian text with the National System (2002). Non-Georgian text is unchanged.
    ///
    /// ქართულ ტექსტს ეროვნული სისტემით (2002) არომანიზებს. არაქართული ტექსტი უცვლელია.
    ///
    /// ```swift
    /// "თბილისი".romanized()                          // "tbilisi"
    /// "წყალტუბო".romanized()                         // "tsqaltubo"
    /// "წყალტუბო".romanized(.nationalWithApostrophes)  // "ts'q'alt'ubo"
    /// "ᲗᲑᲘᲚᲘᲡᲘ".romanized()                          // "TBILISI"
    /// ```
    ///
    /// Mkhedruli has no case, so the result is lowercase. Mtavruli becomes uppercase Latin.
    /// მხედრულს რეგისტრი არ აქვს, ამიტომ შედეგი lowercase-ია. მთავრული ხდება uppercase ლათინური.
    public func romanized(_ romanization: Romanization = .national) -> String {
        var result = ""
        result.reserveCapacity(unicodeScalars.underestimatedCount * 2)
        for scalar in unicodeScalars {
            if scalar.kartuliScript == .mtavruli,
               let latin = romanization.latin(for: scalar.mkhedruliEquivalent) {
                result += latin.uppercased()
            } else if let latin = romanization.latin(for: scalar) {
                result += latin
            } else {
                result.unicodeScalars.append(scalar)
            }
        }
        return result
    }
}
