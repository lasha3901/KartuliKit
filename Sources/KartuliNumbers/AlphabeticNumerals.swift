// Old Georgian alphabetic numerals: each letter has a value, and values are added.
// ძველი ქართული ანბანური რიცხვები: თითოეულ ასოს აქვს მნიშვნელობა და მნიშვნელობები იკრიბება.
//
//   ა 1 ... თ 9, ი 10 ... ჟ 90, რ 100 ... შ 900, ჩ 1000 ... ჰ 9000, ჵ 10000
//   2026 = ც (2000) + კ (20) + ვ (6) = ცკვ

import KartuliCore

/// The letters used for Georgian alphabetic numerals. / ანბანური რიცხვების დამწერლობა.
public enum KartuliAlphabeticNumeralScript: Sendable, Hashable {
    /// Mkhedruli, the default: ცკვ. / მხედრული, ნაგულისხმევი: ცკვ.
    case mkhedruli
    /// Asomtavruli: ႺႩႥ. / ასომთავრული: ႺႩႥ.
    case asomtavruli
}

enum AlphabeticNumerals {
    // Tables: SharedRules.generated.swift, from `rules/data/numbers/alphabetic-numerals.json`.
    // ცხრილები: SharedRules.generated.swift, `rules/data/numbers/alphabetic-numerals.json`-იდან.

    static func mkhedruli(_ n: Int) -> String {
        if n == 10_000 { return String(tenThousand) }
        var result = ""
        let digits = [(n / 1000) % 10, (n / 100) % 10, (n / 10) % 10, n % 10]
        for (digit, letters) in zip(digits, [thousands, hundreds, tens, units]) where digit > 0 {
            result.append(letters[digit - 1])
        }
        return result
    }
}

extension BinaryInteger {
    /// The number as Georgian alphabetic numerals, for 1...10 000, otherwise `nil`.
    ///
    /// რიცხვი ქართული ანბანური რიცხვებით, 1...10 000-ისთვის, სხვა შემთხვევაში `nil`.
    ///
    /// ```swift
    /// 2026.kartuliAlphabeticNumeral()               // "ცკვ"
    /// 2026.kartuliAlphabeticNumeral(.asomtavruli)   // "ႺႩႥ"
    /// 10000.kartuliAlphabeticNumeral()              // "ჵ"
    /// ```
    ///
    /// - Parameter script: The letters to use. Default ``KartuliAlphabeticNumeralScript/mkhedruli``.
    ///   რომელი ასოებით. ნაგულისხმევად ``KartuliAlphabeticNumeralScript/mkhedruli``.
    /// - Returns: The numeral, or `nil` outside 1...10 000. / რიცხვი, ან `nil` 1...10 000-ის გარეთ.
    public func kartuliAlphabeticNumeral(_ script: KartuliAlphabeticNumeralScript = .mkhedruli) -> String? {
        guard let n = Int(exactly: self), (1...10_000).contains(n) else { return nil }
        let text = AlphabeticNumerals.mkhedruli(n)
        switch script {
        case .mkhedruli: return text
        case .asomtavruli: return text.kartuliConverted(to: .asomtavruli)
        }
    }
}
