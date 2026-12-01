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

/// Settings for ``Swift/StringProtocol/kartuliRomanized(_:)``.
///
/// ``Swift/StringProtocol/kartuliRomanized(_:)``-ის პარამეტრები.
public struct KartuliRomanization: Sendable, Hashable {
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
    ///
    /// - Parameter ejectiveMark: How ejectives are marked. Default ``EjectiveMark/none``.
    ///   მკვეთრების აღნიშვნა. ნაგულისხმევად ``EjectiveMark/none``.
    public init(ejectiveMark: EjectiveMark = .none) {
        self.ejectiveMark = ejectiveMark
    }

    /// The National System (2002) without ejective marks. This is the default.
    /// ეროვნული სისტემა (2002) მკვეთრების აღნიშვნის გარეშე. ნაგულისხმევი.
    public static let national = KartuliRomanization(ejectiveMark: .none)

    /// The National System (2002) as published, with apostrophes for ejectives.
    /// ეროვნული სისტემა (2002), როგორც გამოქვეყნდა, მკვეთრებზე აპოსტროფით.
    public static let nationalWithApostrophes = KartuliRomanization(ejectiveMark: .apostrophe)

    /// The romanization of one Mkhedruli letter, or `nil` if the letter is not in the table.
    /// ერთი მხედრული ასოს რომანიზაცია, ან `nil`, თუ ასო ცხრილში არ არის.
    ///
    /// ```swift
    /// KartuliRomanization.national.latin(for: "ღ")                  // "gh"
    /// KartuliRomanization.nationalWithApostrophes.latin(for: "წ")  // "ts'"
    /// KartuliRomanization.national.latin(for: "a")                  // nil
    /// ```
    ///
    /// - Parameter letter: A Mkhedruli letter. / მხედრული ასო.
    /// - Returns: The Latin letters, or `nil`. / ლათინური ასოები, ან `nil`.
    public func latin(for letter: Unicode.Scalar) -> String? {
        guard let entry = Self.table[letter] ?? Self.archaic[letter] else { return nil }
        guard entry.isEjective else { return entry.latin }
        switch ejectiveMark {
        case .apostrophe: return entry.latin + "'"
        case .typographicApostrophe: return entry.latin + "\u{2019}"
        case .none: return entry.latin
        }
    }

    // Tables: SharedRules.generated.swift, from `rules/data/translit/romanization.json`.
    // ცხრილები: SharedRules.generated.swift, `rules/data/translit/romanization.json`-იდან.
    struct Entry: Sendable, Hashable {
        let latin: String
        let isEjective: Bool
    }

}

extension StringProtocol {
    /// Romanizes Georgian text with the National System (2002). Non-Georgian text is unchanged.
    ///
    /// ქართულ ტექსტს ეროვნული სისტემით (2002) არომანიზებს. არაქართული ტექსტი უცვლელია.
    ///
    /// ```swift
    /// "თბილისი".kartuliRomanized()                          // "tbilisi"
    /// "წყალტუბო".kartuliRomanized()                         // "tsqaltubo"
    /// "წყალტუბო".kartuliRomanized(.nationalWithApostrophes)  // "ts'q'alt'ubo"
    /// "ᲗᲑᲘᲚᲘᲡᲘ".kartuliRomanized()                          // "TBILISI"
    /// ```
    ///
    /// Mkhedruli has no case, so the result is lowercase. Mtavruli becomes uppercase Latin
    /// (Mtavruli is used for whole words, never for a first letter only).
    /// მხედრულს რეგისტრი არ აქვს, ამიტომ შედეგი lowercase-ია. მთავრული ხდება uppercase ლათინური
    /// (მთავრულით მთლიანი სიტყვა იწერება და არასდროს მხოლოდ პირველი ასო).
    ///
    /// - Parameter romanization: The settings. Default ``KartuliRomanization/national``.
    ///   პარამეტრები. ნაგულისხმევად ``KartuliRomanization/national``.
    /// - Returns: The romanized string, with no Georgian letters left. / რომანიზებული სტრიქონი, ქართული ასოების გარეშე.
    public func kartuliRomanized(_ romanization: KartuliRomanization = .national) -> String {
        var result = ""
        result.reserveCapacity(unicodeScalars.underestimatedCount * 2)
        for scalar in unicodeScalars {
            if scalar.kartuliScript == .mtavruli,
               let latin = romanization.latin(for: scalar.mkhedruliEquivalent) {
                result += latin.uppercased()
            } else if scalar.kartuliScript == .asomtavruli || scalar.kartuliScript == .nuskhuri,
                      let latin = romanization.latin(for: scalar.mkhedruliEquivalent) {
                // Khutsuri is read like Mkhedruli. / ხუცური მხედრულივით იკითხება.
                result += latin
            } else if let latin = romanization.latin(for: scalar) {
                result += latin
            } else {
                result.unicodeScalars.append(scalar)
            }
        }
        return result
    }
}
