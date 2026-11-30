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
public enum Script: String, Sendable, Hashable, CaseIterable {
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
    public var kartuliScript: Script? {
        // Shared source for the ranges: `rules/data/core/scripts.json`; a test checks every range.
        // დიაპაზონების საერთო წყარო: `rules/data/core/scripts.json`; ტესტი ყველა დიაპაზონს ამოწმებს.
        switch value {
        // Mkhedruli letters. U+10FB (paragraph separator) is punctuation, U+10FC is a modifier letter.
        // მხედრული ასოები. U+10FB (აბზაცის ნიშანი) პუნქტუაციაა, U+10FC - მოდიფიკატორი.
        case 0x10D0...0x10FA, 0x10FD...0x10FF: return .mkhedruli
        case 0x1C90...0x1CBA, 0x1CBD...0x1CBF: return .mtavruli
        case 0x10A0...0x10C5, 0x10C7, 0x10CD: return .asomtavruli
        case 0x2D00...0x2D25, 0x2D27, 0x2D2D: return .nuskhuri
        default: break
        }
        guard properties.isAlphabetic else { return nil }
        switch value {
        case 0x0041...0x005A, 0x0061...0x007A,  // Basic Latin
             0x00C0...0x00D6, 0x00D8...0x00F6, 0x00F8...0x024F,  // Latin-1, Extended-A/B
             0x1E00...0x1EFF,  // Latin Extended Additional
             0xFF21...0xFF3A, 0xFF41...0xFF5A:  // Fullwidth Latin
            return .latin
        case 0x0400...0x052F, 0x1C80...0x1C88, 0x2DE0...0x2DFF, 0xA640...0xA69F:
            return .cyrillic
        default:
            return nil
        }
    }
}

extension Character {
    /// The script of the character's first scalar. See ``Unicode/Scalar/kartuliScript``.
    ///
    /// სიმბოლოს პირველი scalar-ის დამწერლობა.
    public var kartuliScript: Script? {
        unicodeScalars.first?.kartuliScript
    }

    /// `true` if this is a letter of any Georgian script.
    /// `true`, თუ ეს რომელიმე ქართული დამწერლობის ასოა.
    public var isGeorgianLetter: Bool {
        kartuliScript?.isGeorgian ?? false
    }
}
