// Old Georgian alphabetic numerals: each letter has a value, and values are added.
// ძველი ქართული ანბანური რიცხვები: თითოეულ ასოს აქვს მნიშვნელობა და მნიშვნელობები იკრიბება.
//
//   ა 1 ... თ 9, ი 10 ... ჟ 90, რ 100 ... შ 900, ჩ 1000 ... ჰ 9000, ჵ 10000
//   2026 = ც (2000) + კ (20) + ვ (6) = ცკვ

import KartuliCore

/// The letters used for Georgian alphabetic numerals. / ანბანური რიცხვების დამწერლობა.
public enum AlphabeticNumeralScript: Sendable, Hashable {
    /// Mkhedruli, the default: ცკვ. / მხედრული, ნაგულისხმევი: ცკვ.
    case mkhedruli
    /// Asomtavruli: ႺႩႥ. / ასომთავრული: ႺႩႥ.
    case asomtavruli
}

// Shared source for the tables: `rules/data/numbers/alphabetic-numerals.json`; a test compares them.
// ცხრილების საერთო წყარო: `rules/data/numbers/alphabetic-numerals.json`; ტესტი ადარებს.
enum AlphabeticNumerals {
    /// Units, tens, hundreds, thousands: index 0 is the value 1, 10, 100 or 1000.
    /// ერთეულები, ათეულები, ასეულები, ათასეულები.
    static let units = Array("აბგდევზჱთ")
    static let tens = Array("იკლმნჲოპჟ")
    static let hundreds = Array("რსტჳფქღყშ")
    static let thousands = Array("ჩცძწჭხჴჯჰ")
    static let tenThousand: Character = "ჵ"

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
    /// 2026.georgianAlphabeticNumeral()               // "ცკვ"
    /// 2026.georgianAlphabeticNumeral(.asomtavruli)   // "ႺႩႥ"
    /// 10000.georgianAlphabeticNumeral()              // "ჵ"
    /// ```
    public func georgianAlphabeticNumeral(_ script: AlphabeticNumeralScript = .mkhedruli) -> String? {
        guard let n = Int(exactly: self), (1...10_000).contains(n) else { return nil }
        let text = AlphabeticNumerals.mkhedruli(n)
        switch script {
        case .mkhedruli: return text
        case .asomtavruli: return text.mkhedruliToAsomtavruli()
        }
    }
}
