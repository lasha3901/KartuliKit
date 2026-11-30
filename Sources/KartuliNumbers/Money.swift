// Money amounts in Georgian words: "ხუთი ლარი და ოცდაათი თეთრი".
// თანხა ქართული სიტყვებით: „ხუთი ლარი და ოცდაათი თეთრი“.
//
// Georgian uses the singular noun after a number: ხუთი ლარი (not ლარები).
// რიცხვის შემდეგ ქართულში არსებითი სახელი მხოლობითშია: ხუთი ლარი (და არა ლარები).

/// An amount of money stored as whole minor units (tetri, cents), so there is no rounding.
///
/// თანხა მთელ წვრილ ერთეულებში (თეთრი, ცენტი), რომ დამრგვალება არ მოხდეს.
public struct Money: Sendable, Hashable {
    /// A currency with 100 minor units. / ვალუტა 100 წვრილი ერთეულით.
    public enum Currency: Sendable, Hashable, CaseIterable {
        /// ლარი / თეთრი (₾, GEL)
        case lari
        /// დოლარი / ცენტი ($, USD)
        case dollar
        /// ევრო / ცენტი (€, EUR)
        case euro

        /// The major unit word. / ძირითადი ერთეულის სახელი.
        public var majorUnitName: String {
            switch self {
            case .lari: "ლარი"
            case .dollar: "დოლარი"
            case .euro: "ევრო"
            }
        }

        /// The minor unit word. / წვრილი ერთეულის სახელი.
        public var minorUnitName: String {
            switch self {
            case .lari: "თეთრი"
            case .dollar, .euro: "ცენტი"
            }
        }
    }

    /// The amount in minor units: 530 is 5.30. / თანხა წვრილ ერთეულებში: 530 არის 5.30.
    public var minorUnits: Int
    /// The currency. / ვალუტა.
    public var currency: Currency

    /// `Money(minorUnits: 530, currency: .lari)` is 5 lari 30 tetri.
    /// `Money(minorUnits: 530, currency: .lari)` არის 5 ლარი და 30 თეთრი.
    public init(minorUnits: Int, currency: Currency) {
        self.minorUnits = minorUnits
        self.currency = currency
    }

    /// `Money(5, 30, .lari)` is 5 lari 30 tetri. / `Money(5, 30, .lari)` არის 5 ლარი და 30 თეთრი.
    public init(_ major: Int, _ minor: Int = 0, _ currency: Currency) {
        self.init(minorUnits: major * 100 + minor, currency: currency)
    }

    /// Whole major units. / მთელი ძირითადი ერთეულები.
    public var major: Int { abs(minorUnits) / 100 }
    /// Remaining minor units, 0...99. / დარჩენილი წვრილი ერთეულები, 0...99.
    public var minor: Int { abs(minorUnits) % 100 }

    /// The amount in Georgian words, or `nil` if the amount is too large.
    ///
    /// თანხა ქართული სიტყვებით, ან `nil`, თუ თანხა ძალიან დიდია.
    ///
    /// ```swift
    /// Money(5, 30, .lari).kartuliWords()                         // "ხუთი ლარი და ოცდაათი თეთრი"
    /// Money(5, 0, .lari).kartuliWords()                          // "ხუთი ლარი"
    /// Money(5, 0, .lari).kartuliWords(includeZeroMinor: true)    // "ხუთი ლარი და ნული თეთრი"
    /// Money(12, 99, .dollar).kartuliWords()                      // "თორმეტი დოლარი და ოთხმოცდაცხრამეტი ცენტი"
    /// ```
    ///
    /// - Parameter includeZeroMinor: Also write "ნული თეთრი" when there are no minor units. Default `false`.
    ///   „ნული თეთრი“-ს დაწერა, როცა წვრილი ერთეული არ არის. ნაგულისხმევად `false`.
    public func kartuliWords(includeZeroMinor: Bool = false) -> String? {
        guard let majorWords = major.kartuliWords, let minorWords = minor.kartuliWords else { return nil }
        var text = majorWords + " " + currency.majorUnitName
        if minor != 0 || includeZeroMinor {
            text += " და " + minorWords + " " + currency.minorUnitName
        }
        return minorUnits < 0 ? "მინუს " + text : text
    }
}
