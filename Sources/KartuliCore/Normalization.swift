// Normalization of Georgian text before comparing, storing or searching it.
// ქართული ტექსტის ნორმალიზაცია შედარებამდე, შენახვამდე ან ძებნამდე.

/// Steps that ``Swift/StringProtocol/kartuliNormalized(_:)`` can apply.
///
/// ნაბიჯები, რომლებსაც ``Swift/StringProtocol/kartuliNormalized(_:)`` ასრულებს.
public struct NormalizationOptions: OptionSet, Sendable, Hashable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }

    /// Mtavruli → Mkhedruli. / მთავრული → მხედრული.
    public static let mtavruliToMkhedruli = NormalizationOptions(rawValue: 1 << 0)
    /// Asomtavruli and Nuskhuri → Mkhedruli. / ასომთავრული და ნუსხური → მხედრული.
    public static let khutsuriToMkhedruli = NormalizationOptions(rawValue: 1 << 1)
    /// Removes invisible characters: zero-width space/joiners, BOM, soft hyphen.
    /// შლის უხილავ სიმბოლოებს: zero-width space/joiner, BOM, soft hyphen.
    public static let removeInvisibles = NormalizationOptions(rawValue: 1 << 2)
    /// Replaces runs of whitespace with one space and trims the ends.
    /// ზედმეტ ჰარებს ერთით ცვლის და კიდეებს ასუფთავებს.
    public static let collapseWhitespace = NormalizationOptions(rawValue: 1 << 3)

    /// Safe default: Mtavruli → Mkhedruli and invisible characters removed.
    /// უსაფრთხო ნაგულისხმევი: მთავრული → მხედრული და უხილავი სიმბოლოების წაშლა.
    public static let `default`: NormalizationOptions = [.mtavruliToMkhedruli, .removeInvisibles]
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
    public func kartuliNormalized(_ options: NormalizationOptions = .default) -> String {
        var scalars = String.UnicodeScalarView()
        var pendingSpace = false
        for var scalar in unicodeScalars {
            if options.contains(.removeInvisibles), Self.invisibles.contains(scalar.value) { continue }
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

    /// Shared source: `rules/data/core/scripts.json` (`invisibles`); a test compares them.
    /// საერთო წყარო: `rules/data/core/scripts.json` (`invisibles`); ტესტი ადარებს.
    static var invisibles: Set<UInt32> {
        [0x200B, 0x200C, 0x200D, 0x2060, 0xFEFF, 0x00AD]
    }
}
