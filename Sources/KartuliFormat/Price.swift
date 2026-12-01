// Prices: „1 234.50 ₾“, „5 ₾“, „5 $“.
// ფასები: „1 234.50 ₾“, „5 ₾“, „5 $“.

import KartuliNumbers

extension KartuliMoney.Currency {
    /// The currency sign: ₾, $, €. / ვალუტის ნიშანი: ₾, $, €.
    ///
    /// The signs: SharedRules.generated.swift, from `rules/data/format/price.json`.
    /// ნიშნები: SharedRules.generated.swift, `rules/data/format/price.json`-იდან.
    public var symbol: String { Self.symbols[self] ?? "" }
}

extension KartuliMoney {
    /// The price as written in Georgian: a point before the tetri, a no-break space between thousands, the sign
    /// after the number for every currency. Whole amounts have no `.00` unless `alwaysShowsMinor` is `true`.
    ///
    /// ფასი ქართულად: თეთრის წინ წერტილი, ათასებს შორის უწყვეტი ჰარი, ნიშანი რიცხვის შემდეგ ყველა ვალუტაში.
    /// მთელ თანხას `.00` არ აქვს, თუ `alwaysShowsMinor` არ არის `true`.
    ///
    /// ```swift
    /// KartuliMoney(1234, 50, .lari).formatted()                      // "1 234.50 ₾"
    /// KartuliMoney(5, 0, .lari).formatted()                          // "5 ₾"
    /// KartuliMoney(5, 0, .lari).formatted(alwaysShowsMinor: true)    // "5.00 ₾"
    /// KartuliMoney(5, 0, .dollar).formatted()                        // "5 $"
    /// ```
    ///
    /// The spaces are U+00A0, so a price never breaks across lines.
    /// ჰარები U+00A0-ია, რომ ფასი ორ ხაზზე არ გაიყოს.
    ///
    /// - Parameter alwaysShowsMinor: Writes `.00` for whole amounts too. Default `false`.
    ///   მთელ თანხასაც `.00`-ით წერს. ნაგულისხმევად `false`.
    /// - Returns: The price as text. / ფასი ტექსტად.
    public func formatted(alwaysShowsMinor: Bool = false) -> String {
        var text = minorUnits < 0 ? "-" : ""
        text += major.kartuliGrouped
        if minor != 0 || alwaysShowsMinor {
            text += "." + (minor < 10 ? "0\(minor)" : "\(minor)")
        }
        return text + "\u{00A0}" + currency.symbol
    }
}

extension BinaryInteger {
    /// The digits grouped by thousands with a no-break space: `1234567.kartuliGrouped` → „1 234 567“.
    /// ციფრები ათასებად დაჯგუფებული უწყვეტი ჰარით: `1234567.kartuliGrouped` → „1 234 567“.
    public var kartuliGrouped: String {
        let digits = String(magnitude)
        var result = ""
        for (index, digit) in digits.enumerated() {
            if index > 0 && (digits.count - index) % 3 == 0 { result += "\u{00A0}" }
            result.append(digit)
        }
        return (self < 0 ? "-" : "") + result
    }
}
