// Script detection for single characters and Unicode scalars.
// დამწერლობის ამოცნობა ცალკეული სიმბოლოსა და Unicode scalar-ისთვის.

/// A writing system that KartuliKit can recognize.
///
/// KartuliKit-ისთვის ცნობილი დამწერლობა.
///
/// Georgian has three historical scripts. Modern text uses **Mkhedruli**.
/// **Mtavruli** is the "capital" form of Mkhedruli (Unicode 11, 2018).
/// **Asomtavruli** and **Nuskhuri** together form Khutsuri, the ecclesiastical script.
///
/// ქართულს სამი ისტორიული დამწერლობა აქვს. თანამედროვე ტექსტი **მხედრულით** იწერება.
/// **მთავრული** მხედრულის „მთავრული“ ფორმაა (Unicode 11, 2018).
/// **ასომთავრული** და **ნუსხური** ერთად ხუცურს ქმნიან.
public enum KartuliScript: String, Sendable, Hashable, CaseIterable {
    /// Modern Georgian letters, U+10D0-U+10FF. / თანამედროვე ქართული, U+10D0-U+10FF.
    case mkhedruli
    /// Georgian capitals, U+1C90-U+1CBF. / მთავრული, U+1C90-U+1CBF.
    case mtavruli
    /// Old capitals, U+10A0-U+10CD. / ასომთავრული, U+10A0-U+10CD.
    case asomtavruli
    /// Old minuscule, U+2D00-U+2D2D. / ნუსხური, U+2D00-U+2D2D.
    case nuskhuri
    /// Latin letters (any Latin block). / ლათინური ასოები.
    case latin
    /// Cyrillic letters. Often mixed into Georgian text by mistake (homoglyphs).
    /// კირილიცა. ხშირად შემთხვევით ერევა ტექსტში (მსგავსი ასოები).
    case cyrillic

    /// `true` for the four Georgian scripts. / `true` ოთხივე ქართული დამწერლობისთვის.
    public var isGeorgian: Bool {
        switch self {
        case .mkhedruli, .mtavruli, .asomtavruli, .nuskhuri: true
        case .latin, .cyrillic: false
        }
    }
}

extension Unicode.Scalar {
    /// The script of this scalar if it is a letter of a known script, otherwise `nil`.
    /// Digits, spaces and punctuation return `nil`.
    ///
    /// ასოს დამწერლობა, ან `nil` - ციფრებისთვის, ჰარისთვის და პუნქტუაციისთვის.
    ///
    /// ```swift
    /// ("ა" as Unicode.Scalar).kartuliScript  // .mkhedruli
    /// ("Ა" as Unicode.Scalar).kartuliScript  // .mtavruli
    /// ("1" as Unicode.Scalar).kartuliScript  // nil
    /// ```
    public var kartuliScript: KartuliScript? {
        // The ranges: SharedRules.generated.swift, from `rules/data/core/scripts.json`.
        // დიაპაზონები: SharedRules.generated.swift, `rules/data/core/scripts.json`-იდან.
        // U+10FB (paragraph separator) is punctuation, U+10FC is a modifier letter: no script.
        // U+10FB (აბზაცის ნიშანი) პუნქტუაციაა, U+10FC - მოდიფიკატორი: დამწერლობა არ აქვს.
        guard let script = scriptRange else { return nil }
        switch script {
        case .latin, .cyrillic: return properties.isAlphabetic ? script : nil
        default: return script
        }
    }
}

extension Character {
    /// The script of the character's first scalar. See ``Unicode/Scalar/kartuliScript``.
    ///
    /// სიმბოლოს პირველი scalar-ის დამწერლობა.
    public var kartuliScript: KartuliScript? {
        unicodeScalars.first?.kartuliScript
    }

    /// `true` if this is a letter of any Georgian script.
    /// `true`, თუ ეს რომელიმე ქართული დამწერლობის ასოა.
    public var isGeorgianLetter: Bool {
        kartuliScript?.isGeorgian ?? false
    }
}
