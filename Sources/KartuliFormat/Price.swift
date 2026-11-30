// Prices: „1 234.50 ₾“, „5 ₾“, „5 $“.
// ფასები: „1 234.50 ₾“, „5 ₾“, „5 $“.

import KartuliNumbers

extension Money.Currency {
    /// The currency sign: ₾, $, €. / ვალუტის ნიშანი: ₾, $, €.
    ///
    /// Shared source: `rules/data/format/price.json`; a test compares them.
    /// საერთო წყარო: `rules/data/format/price.json`; ტესტი ადარებს.
    public var symbol: String {
        switch self {
        case .lari: "₾"
        case .dollar: "$"
        case .euro: "€"
        }
    }
}

extension Money {
    /// The price as written in Georgian: a point before the tetri, a no-break space between thousands, the sign
    /// after the number for every currency. Whole amounts have no `.00` unless `alwaysShowsMinor` is `true`.
    ///
    /// ფასი ქართულად: თეთრის წინ წერტილი, ათასებს შორის უწყვეტი ჰარი, ნიშანი რიცხვის შემდეგ ყველა ვალუტაში.
    /// მთელ თანხას `.00` არ აქვს, თუ `alwaysShowsMinor` არ არის `true`.
    ///
    /// ```swift
    /// Money(1234, 50, .lari).kartuliFormatted()                      // "1 234.50 ₾"
    /// Money(5, 0, .lari).kartuliFormatted()                          // "5 ₾"
    /// Money(5, 0, .lari).kartuliFormatted(alwaysShowsMinor: true)    // "5.00 ₾"
    /// Money(5, 0, .dollar).kartuliFormatted()                        // "5 $"
    /// ```
    ///
    /// The spaces are U+00A0, so a price never breaks across lines.
    /// ჰარები U+00A0-ია, რომ ფასი ორ ხაზზე არ გაიყოს.
    public func kartuliFormatted(alwaysShowsMinor: Bool = false) -> String {
        var text = minorUnits < 0 ? "-" : ""
        text += kartuliGrouped(major)
        if minor != 0 || alwaysShowsMinor {
            text += "." + (minor < 10 ? "0\(minor)" : "\(minor)")
        }
        return text + "\u{00A0}" + currency.symbol
    }
}

/// Groups digits by thousands with a no-break space: `1234567` → „1 234 567“.
/// ციფრების დაჯგუფება ათასებად უწყვეტი ჰარით: `1234567` → „1 234 567“.
public func kartuliGrouped(_ value: Int) -> String {
    let digits = String(value.magnitude)
    var result = ""
    for (index, digit) in digits.enumerated() {
        if index > 0 && (digits.count - index) % 3 == 0 { result += "\u{00A0}" }
        result.append(digit)
    }
    return (value < 0 ? "-" : "") + result
}
