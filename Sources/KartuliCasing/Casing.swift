// Case conversion that keeps Georgian text readable.
// რეგისტრის გადაყვანა, რომელიც ქართულ ტექსტს კითხვადს ტოვებს.
//
// Since Unicode 11, `"ქართული".uppercased()` returns Mtavruli ("ᲥᲐᲠᲗᲣᲚᲘ").
// Georgian has no letter case in everyday writing, many fonts lack Mtavruli,
// and UI that uppercases labels (buttons, section headers) turns Georgian into Mtavruli.
//
// Unicode 11-დან `"ქართული".uppercased()` მთავრულს აბრუნებს ("ᲥᲐᲠᲗᲣᲚᲘ").
// ქართულ ყოველდღიურ წერაში რეგისტრი არ არის, ბევრ შრიფტს მთავრული არ აქვს,
// და UI, რომელიც წარწერებს uppercase-ით აჩვენებს, ქართულს მთავრულად აქცევს.

import KartuliCore

/// What uppercasing does with Georgian (Mkhedruli) letters.
///
/// რას აკეთებს uppercase ქართულ (მხედრულ) ასოებთან.
public enum GeorgianUppercasing: Sendable, Hashable {
    /// Keep Mkhedruli as it is. Other scripts are uppercased normally. This is the default.
    /// მხედრული რჩება უცვლელი. სხვა დამწერლობები ჩვეულებრივ გადადის. ნაგულისხმევი.
    case preserve
    /// Convert Mkhedruli to Mtavruli, like `String.uppercased()` does.
    /// მხედრული გადადის მთავრულში, როგორც `String.uppercased()`.
    case mtavruli
}

extension StringProtocol {
    /// Uppercases the string while controlling what happens to Georgian letters.
    ///
    /// uppercase, სადაც ქართული ასოების ქცევას თავად აკონტროლებ.
    ///
    /// ```swift
    /// "Tbilisi თბილისი".kartuliUppercased()               // "TBILISI თბილისი"
    /// "Tbilisi თბილისი".kartuliUppercased(georgian: .mtavruli) // "TBILISI ᲗᲑᲘᲚᲘᲡᲘ"
    /// ```
    ///
    /// Asomtavruli and Nuskhuri (Khutsuri) keep their standard Unicode casing in both modes.
    /// ასომთავრული და ნუსხური (ხუცური) ორივე რეჟიმში Unicode-ის სტანდარტულ რეგისტრს იცავს.
    public func kartuliUppercased(georgian: GeorgianUppercasing = .preserve) -> String {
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
