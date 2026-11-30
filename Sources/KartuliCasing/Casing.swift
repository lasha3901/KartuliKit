// Case conversion with control over Georgian letters.
// რეგისტრის გადაყვანა ქართული ასოების კონტროლით.
//
// Since Unicode 11, `"ქართული".uppercased()` returns Mtavruli ("ᲥᲐᲠᲗᲣᲚᲘ"). Mtavruli is used for whole
// words or phrases to emphasize them (headings), so uppercasing to Mtavruli is the default. Some fonts
// lack Mtavruli, and some UI uppercases labels on its own; `.preserve` keeps Mkhedruli for those cases.
//
// Unicode 11-დან `"ქართული".uppercased()` მთავრულს აბრუნებს ("ᲥᲐᲠᲗᲣᲚᲘ"). მთავრულით მთლიანი სიტყვა ან
// ფრაზა იწერება გამოსაკვეთად (სათაურები), ამიტომ ნაგულისხმევად uppercase მთავრულს იძლევა. ზოგ შრიფტს
// მთავრული არ აქვს და ზოგი UI წარწერებს თავად ადიდებს; ასეთ დროს `.preserve` მხედრულს ტოვებს.

import KartuliCore

/// What uppercasing does with Georgian (Mkhedruli) letters.
///
/// რას აკეთებს uppercase ქართულ (მხედრულ) ასოებთან.
public enum GeorgianUppercasing: Sendable, Hashable {
    /// Convert Mkhedruli to Mtavruli, like `String.uppercased()` does. This is the default:
    /// when Latin is uppercased, Georgian is too.
    /// მხედრული გადადის მთავრულში, როგორც `String.uppercased()`. ნაგულისხმევი:
    /// როცა ლათინური uppercase-ში გადადის, ქართულიც გადადის.
    case mtavruli
    /// Keep Mkhedruli as it is; other scripts are uppercased normally. Use it when the font has no
    /// Mtavruli or when the system uppercases a label you did not mean to emphasize.
    /// მხედრული რჩება უცვლელი, სხვა დამწერლობები ჩვეულებრივ გადადის. გამოიყენე, როცა შრიფტს
    /// მთავრული არ აქვს ან სისტემა ისეთ წარწერას ადიდებს, რომლის გამოკვეთაც არ გინდოდა.
    case preserve
}

extension StringProtocol {
    /// Uppercases the string while controlling what happens to Georgian letters.
    ///
    /// uppercase, სადაც ქართული ასოების ქცევას თავად აკონტროლებ.
    ///
    /// ```swift
    /// "Tbilisi თბილისი".kartuliUppercased()                    // "TBILISI ᲗᲑᲘᲚᲘᲡᲘ"
    /// "Tbilisi თბილისი".kartuliUppercased(georgian: .preserve) // "TBILISI თბილისი"
    /// ```
    ///
    /// Asomtavruli and Nuskhuri (Khutsuri) keep their standard Unicode casing in both modes.
    /// ასომთავრული და ნუსხური (ხუცური) ორივე რეჟიმში Unicode-ის სტანდარტულ რეგისტრს იცავს.
    public func kartuliUppercased(georgian: GeorgianUppercasing = .mtavruli) -> String {
        switch georgian {
        case .mtavruli:
            return uppercased()
        case .preserve:
            // Uppercase only the runs that are not Mkhedruli, so context-dependent
            // mappings (for example "ß" → "SS") still work inside each run.
            // uppercase მხოლოდ არა-მხედრულ მონაკვეთებზე, რომ კონტექსტური წესები
            // (მაგალითად "ß" → "SS") თითოეულ მონაკვეთში იმუშაოს.
            return transformingRuns(where: { $0.kartuliScript != .mkhedruli }) { $0.uppercased() }
        }
    }

    /// Lowercases the string. Mtavruli becomes Mkhedruli, other scripts are lowercased normally.
    /// This is the same as `lowercased()`; it exists for symmetry and discoverability.
    ///
    /// lowercase. მთავრული ხდება მხედრული, სხვა დამწერლობები ჩვეულებრივ გადადის.
    /// იგივეა, რაც `lowercased()`; არსებობს სიმეტრიისთვის.
    public func kartuliLowercased() -> String {
        lowercased()
    }

    /// `true` if the string contains at least one Mtavruli letter.
    /// `true`, თუ სტრიქონში ერთი მთავრული ასო მაინც არის.
    public var containsMtavruli: Bool {
        unicodeScalars.contains { $0.kartuliScript == .mtavruli }
    }

    /// Splits the scalars into runs by `predicate` and transforms only the matching runs.
    /// scalar-ებს `predicate`-ით მონაკვეთებად ყოფს და მხოლოდ შესაბამისებს გარდაქმნის.
    func transformingRuns(
        where predicate: (Unicode.Scalar) -> Bool,
        _ transform: (String) -> String
    ) -> String {
        var result = ""
        var run = String.UnicodeScalarView()
        var runMatches: Bool?
        func flush() {
            guard !run.isEmpty else { return }
            let text = String(run)
            result += runMatches == true ? transform(text) : text
            run = String.UnicodeScalarView()
        }
        for scalar in unicodeScalars {
            let matches = predicate(scalar)
            if matches != runMatches { flush(); runMatches = matches }
            run.append(scalar)
        }
        flush()
        return result
    }
}
