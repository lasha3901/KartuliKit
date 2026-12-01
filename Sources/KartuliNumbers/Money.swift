// KartuliMoney amounts in Georgian words: "ხუთი ლარი და ოცდაათი თეთრი".
// თანხა ქართული სიტყვებით: „ხუთი ლარი და ოცდაათი თეთრი“.
//
// Georgian uses the singular noun after a number: ხუთი ლარი (not ლარები).
// რიცხვის შემდეგ ქართულში არსებითი სახელი მხოლობითშია: ხუთი ლარი (და არა ლარები).

/// An amount of money stored as whole minor units (tetri, cents), so there is no rounding.
///
/// თანხა მთელ წვრილ ერთეულებში (თეთრი, ცენტი), რომ დამრგვალება არ მოხდეს.
public struct KartuliMoney: Sendable, Hashable {
    /// A currency with 100 minor units. / ვალუტა 100 წვრილი ერთეულით.
    public enum Currency: Sendable, Hashable, CaseIterable {
        /// ლარი / თეთრი (₾, GEL)
        case lari
        /// დოლარი / ცენტი ($, USD)
        case dollar
        /// ევრო / ცენტი (€, EUR)
        case euro

        // Names: SharedRules.generated.swift, from `rules/data/numbers/money.json`.
        // სახელები: SharedRules.generated.swift, `rules/data/numbers/money.json`-იდან.

        /// The major unit word. / ძირითადი ერთეულის სახელი.
        public var majorUnitName: String { Self.unitNames[self]?.major ?? "" }

        /// The minor unit word. / წვრილი ერთეულის სახელი.
        public var minorUnitName: String { Self.unitNames[self]?.minor ?? "" }
    }

    /// The amount in minor units: 530 is 5.30. / თანხა წვრილ ერთეულებში: 530 არის 5.30.
    public var minorUnits: Int
    /// The currency. / ვალუტა.
    public var currency: Currency

    /// `KartuliMoney(minorUnits: 530, currency: .lari)` is 5 lari 30 tetri.
    /// `KartuliMoney(minorUnits: 530, currency: .lari)` არის 5 ლარი და 30 თეთრი.
    ///
    /// - Parameters:
    ///   - minorUnits: The whole amount in minor units, negative for minus. / მთელი თანხა წვრილ ერთეულებში, მინუსი უარყოფითით.
    ///   - currency: The currency. / ვალუტა.
    public init(minorUnits: Int, currency: Currency) {
        self.minorUnits = minorUnits
        self.currency = currency
    }

    /// `KartuliMoney(5, 30, .lari)` is 5 lari 30 tetri, `KartuliMoney(-5, 30, .lari)` is minus 5 lari 30 tetri.
    /// `minor` must be 0...99; the sign comes from `major`. For -0.30 use `init(minorUnits:currency:)`.
    ///
    /// `KartuliMoney(5, 30, .lari)` არის 5 ლარი და 30 თეთრი, `KartuliMoney(-5, 30, .lari)` - მინუს 5 ლარი და 30 თეთრი.
    /// `minor` უნდა იყოს 0...99; ნიშანს `major` განსაზღვრავს. -0.30-ისთვის გამოიყენე `init(minorUnits:currency:)`.
    ///
    /// - Parameters:
    ///   - major: Major units (lari, dollars), with the sign. / ძირითადი ერთეულები (ლარი, დოლარი), ნიშნით.
    ///   - minor: Minor units (tetri, cents), 0...99. Default 0. / წვრილი ერთეულები (თეთრი, ცენტი), 0...99. ნაგულისხმევად 0.
    ///   - currency: The currency. / ვალუტა.
    public init(_ major: Int, _ minor: Int = 0, _ currency: Currency) {
        precondition((0...99).contains(minor), "minor must be 0...99 / minor უნდა იყოს 0...99")
        self.init(minorUnits: major < 0 ? major * 100 - minor : major * 100 + minor, currency: currency)
    }

    /// Whole major units. / მთელი ძირითადი ერთეულები.
    public var major: Int { abs(minorUnits) / 100 }
    /// Remaining minor units, 0...99. / დარჩენილი წვრილი ერთეულები, 0...99.
    public var minor: Int { abs(minorUnits) % 100 }

    /// The amount in Georgian words, or `nil` if the amount is too large.
    /// A zero part is left out by default; a zero amount is "ნული ლარი".
    ///
    /// თანხა ქართული სიტყვებით, ან `nil`, თუ თანხა ძალიან დიდია.
    /// ნულოვანი ნაწილი ნაგულისხმევად გამოტოვებულია; ნულოვანი თანხა არის „ნული ლარი“.
    ///
    /// ```swift
    /// KartuliMoney(5, 30, .lari).words()                         // "ხუთი ლარი და ოცდაათი თეთრი"
    /// KartuliMoney(5, 0, .lari).words()                          // "ხუთი ლარი"
    /// KartuliMoney(5, 0, .lari).words(includeZeroMinor: true)    // "ხუთი ლარი და ნული თეთრი"
    /// KartuliMoney(0, 30, .lari).words()                         // "ოცდაათი თეთრი"
    /// KartuliMoney(0, 30, .lari).words(includeZeroMajor: true)   // "ნული ლარი და ოცდაათი თეთრი"
    /// ```
    ///
    /// - Parameters:
    ///   - includeZeroMajor: Also write "ნული ლარი" when there are no major units. Default `false`.
    ///     „ნული ლარი“-ს დაწერა, როცა ძირითადი ერთეული არ არის. ნაგულისხმევად `false`.
    ///   - includeZeroMinor: Also write "ნული თეთრი" when there are no minor units. Default `false`.
    ///     „ნული თეთრი“-ს დაწერა, როცა წვრილი ერთეული არ არის. ნაგულისხმევად `false`.
    /// - Returns: The words, or `nil` outside ``kartuliWordsRange``. / სიტყვები, ან `nil` ``kartuliWordsRange``-ის გარეთ.
    public func words(includeZeroMajor: Bool = false, includeZeroMinor: Bool = false) -> String? {
        guard let majorWords = major.kartuliWords, let minorWords = minor.kartuliWords else { return nil }
        let majorPart = majorWords + " " + currency.majorUnitName
        let minorPart = minorWords + " " + currency.minorUnitName
        var parts: [String] = []
        if major != 0 || includeZeroMajor || minor == 0 { parts.append(majorPart) }
        if minor != 0 || includeZeroMinor { parts.append(minorPart) }
        let text = parts.joined(separator: " და ")
        return minorUnits < 0 ? "მინუს " + text : text
    }
}
