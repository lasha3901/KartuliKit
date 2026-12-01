// Normalization of Georgian text before comparing, storing or searching it.
// ქართული ტექსტის ნორმალიზაცია შედარებამდე, შენახვამდე ან ძებნამდე.

/// Steps that ``Swift/StringProtocol/kartuliNormalized(_:)`` can apply.
///
/// ნაბიჯები, რომლებსაც ``Swift/StringProtocol/kartuliNormalized(_:)`` ასრულებს.
public struct KartuliNormalizationOptions: OptionSet, Sendable, Hashable {
    /// The bits of the set options. / ჩართული ნაბიჯების ბიტები.
    public let rawValue: Int
    /// Creates options from bits; prefer the named options. / ქმნის ბიტებიდან; უმჯობესია სახელიანი ნაბიჯები.
    ///
    /// - Parameter rawValue: The bits. / ბიტები.
    public init(rawValue: Int) { self.rawValue = rawValue }

    /// Mtavruli → Mkhedruli. / მთავრული → მხედრული.
    public static let mtavruliToMkhedruli = KartuliNormalizationOptions(rawValue: 1 << 0)
    /// Asomtavruli and Nuskhuri → Mkhedruli. / ასომთავრული და ნუსხური → მხედრული.
    public static let khutsuriToMkhedruli = KartuliNormalizationOptions(rawValue: 1 << 1)
    /// Removes invisible characters: zero-width space/joiners, BOM, soft hyphen.
    /// შლის უხილავ სიმბოლოებს: zero-width space/joiner, BOM, soft hyphen.
    public static let removeInvisibles = KartuliNormalizationOptions(rawValue: 1 << 2)
    /// Replaces runs of whitespace with one space and trims the ends.
    /// ზედმეტ ჰარებს ერთით ცვლის და კიდეებს ასუფთავებს.
    public static let collapseWhitespace = KartuliNormalizationOptions(rawValue: 1 << 3)

    /// Safe default: Mtavruli → Mkhedruli and invisible characters removed.
    /// უსაფრთხო ნაგულისხმევი: მთავრული → მხედრული და უხილავი სიმბოლოების წაშლა.
    public static let `default`: KartuliNormalizationOptions = [.mtavruliToMkhedruli, .removeInvisibles]
}

extension StringProtocol {
    /// Returns a normalized copy of the string.
    ///
    /// აბრუნებს სტრიქონის ნორმალიზებულ ასლს.
    ///
    /// ```swift
    /// "ᲗᲑᲘᲚᲘ\u{200B}ᲡᲘ".kartuliNormalized()  // "თბილისი"
    /// ```
    ///
    /// Swift already compares strings by canonical equivalence, so Unicode NFC is not needed here.
    /// Swift სტრიქონებს უკვე კანონიკური ეკვივალენტობით ადარებს, ამიტომ NFC აქ საჭირო არ არის.
    ///
    /// - Parameter options: The steps to apply. Default ``KartuliNormalizationOptions/default``.
    ///   შესასრულებელი ნაბიჯები. ნაგულისხმევად ``KartuliNormalizationOptions/default``.
    /// - Returns: The normalized string. / ნორმალიზებული სტრიქონი.
    public func kartuliNormalized(_ options: KartuliNormalizationOptions = .default) -> String {
        var scalars = String.UnicodeScalarView()
        var pendingSpace = false
        for var scalar in unicodeScalars {
            if options.contains(.removeInvisibles), String.invisibles.contains(scalar.value) { continue }
            switch scalar.kartuliScript {
            case .mtavruli where options.contains(.mtavruliToMkhedruli),
                 .asomtavruli where options.contains(.khutsuriToMkhedruli),
                 .nuskhuri where options.contains(.khutsuriToMkhedruli):
                scalar = scalar.mkhedruliEquivalent
            default: break
            }
            if options.contains(.collapseWhitespace), scalar.properties.isWhitespace {
                pendingSpace = !scalars.isEmpty
                continue
            }
            if pendingSpace { scalars.append(" "); pendingSpace = false }
            scalars.append(scalar)
        }
        return String(scalars)
    }
}
