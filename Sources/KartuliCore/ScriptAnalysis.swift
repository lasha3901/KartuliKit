// Script analysis for whole strings: which scripts appear, and where they mix.
// მთლიანი სტრიქონის ანალიზი: რომელი დამწერლობებია და სად ერევა ერთმანეთში.

extension StringProtocol {
    /// All scripts that appear in the string.
    /// სტრიქონში არსებული ყველა დამწერლობა.
    ///
    /// ```swift
    /// "Hello გამარჯობა".kartuliScripts  // [.latin, .mkhedruli]
    /// ```
    public var kartuliScripts: Set<KartuliScript> {
        var result = Set<KartuliScript>()
        for scalar in unicodeScalars {
            if let script = scalar.kartuliScript { result.insert(script) }
        }
        return result
    }

    /// The script with the most letters, or `nil` if the string has no letters.
    /// Ties are broken by the order of `KartuliScript.allCases`.
    ///
    /// ყველაზე მეტი ასოს მქონე დამწერლობა, ან `nil`, თუ ასოები არ არის.
    public var dominantKartuliScript: KartuliScript? {
        var counts: [KartuliScript: Int] = [:]
        for scalar in unicodeScalars {
            if let script = scalar.kartuliScript { counts[script, default: 0] += 1 }
        }
        return KartuliScript.allCases
            .filter { counts[$0] != nil }
            .max { counts[$0]! < counts[$1]! }
    }

    /// `true` if the string has at least one Georgian letter in any script.
    /// `true`, თუ სტრიქონში ერთი ქართული ასო მაინც არის.
    public var containsGeorgian: Bool {
        unicodeScalars.contains { $0.kartuliScript?.isGeorgian ?? false }
    }

    /// Words that mix Georgian letters with Latin or Cyrillic letters.
    /// Usually a typo or a look-alike letter, for example a Latin `o` inside a Georgian word.
    ///
    /// სიტყვები, სადაც ქართული ასოები ლათინურს ან კირილიცას ერევა.
    /// ჩვეულებრივ ეს შეცდომაა, მაგალითად ლათინური `o` ქართულ სიტყვაში.
    ///
    /// ```swift
    /// "თბილისი და ქუთaისი".kartuliMixedScriptWords  // ["ქუთaისი"]
    /// ```
    ///
    /// Words are split on anything that is not a letter, digit, hyphen or apostrophe.
    /// სიტყვები იყოფა ყველაფერზე, რაც ასო, ციფრი, დეფისი ან აპოსტროფი არ არის.
    public var kartuliMixedScriptWords: [SubSequence] {
        split { !($0.isLetter || $0.isNumber || $0 == "-" || $0 == "'") }
            .filter { word in
                let scripts = word.kartuliScripts
                return scripts.contains(where: \.isGeorgian) && scripts.contains(where: { !$0.isGeorgian })
            }
    }
}
