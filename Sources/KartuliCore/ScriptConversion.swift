// Letter-by-letter conversion between Georgian scripts.
// ასო-ასო გადაყვანა ქართულ დამწერლობებს შორის.
//
// Unicode orders all four Georgian scripts the same way, so each letter maps by its offset.
// Unicode-ში ოთხივე ქართული დამწერლობა ერთი რიგითაა, ამიტომ ასოები ოფსეტით ემთხვევა.

enum ScalarOffsets {
    static let mkhedruliStart: UInt32 = 0x10D0
    static let mtavruliStart: UInt32 = 0x1C90
    static let asomtavruliStart: UInt32 = 0x10A0
    static let nuskhuriStart: UInt32 = 0x2D00
}

extension Unicode.Scalar {
    /// The Mkhedruli letter for a Mtavruli, Asomtavruli or Nuskhuri letter, otherwise `self`.
    ///
    /// შესაბამისი მხედრული ასო მთავრულის, ასომთავრულის ან ნუსხურისთვის, სხვა შემთხვევაში `self`.
    package var mkhedruliEquivalent: Unicode.Scalar {
        let base: UInt32
        switch kartuliScript {
        case .mtavruli: base = ScalarOffsets.mtavruliStart
        case .asomtavruli: base = ScalarOffsets.asomtavruliStart
        case .nuskhuri: base = ScalarOffsets.nuskhuriStart
        default: return self
        }
        return Unicode.Scalar(value - base + ScalarOffsets.mkhedruliStart) ?? self
    }

    /// The Mtavruli letter for a Mkhedruli letter, otherwise `self`.
    /// Mkhedruli letters without a Mtavruli form (U+10FB, U+10FC) stay as they are.
    ///
    /// შესაბამისი მთავრული ასო მხედრულისთვის, სხვა შემთხვევაში `self`.
    package var mtavruliEquivalent: Unicode.Scalar {
        guard kartuliScript == .mkhedruli,
              let scalar = Unicode.Scalar(value - ScalarOffsets.mkhedruliStart + ScalarOffsets.mtavruliStart),
              scalar.kartuliScript == .mtavruli
        else { return self }
        return scalar
    }
}

extension Unicode.Scalar {
    /// The Asomtavruli letter for a Mkhedruli letter, otherwise `self`.
    /// შესაბამისი ასომთავრული ასო მხედრულისთვის, სხვა შემთხვევაში `self`.
    package var asomtavruliEquivalent: Unicode.Scalar {
        guard kartuliScript == .mkhedruli,
              let scalar = Unicode.Scalar(value - ScalarOffsets.mkhedruliStart + ScalarOffsets.asomtavruliStart),
              scalar.kartuliScript == .asomtavruli
        else { return self }
        return scalar
    }
}

extension Unicode.Scalar {
    /// The Nuskhuri letter for a Mkhedruli letter, otherwise `self`.
    /// შესაბამისი ნუსხური ასო მხედრულისთვის, სხვა შემთხვევაში `self`.
    package var nuskhuriEquivalent: Unicode.Scalar {
        guard kartuliScript == .mkhedruli,
              let scalar = Unicode.Scalar(value - ScalarOffsets.mkhedruliStart + ScalarOffsets.nuskhuriStart),
              scalar.kartuliScript == .nuskhuri
        else { return self }
        return scalar
    }

    /// This Georgian letter in `script`, or `self` when there is no such letter.
    /// ეს ქართული ასო `script` დამწერლობაში, ან `self`, თუ ასეთი ასო არ არსებობს.
    func converted(to script: KartuliScript) -> Unicode.Scalar {
        guard kartuliScript?.isGeorgian == true else { return self }
        let mkhedruli = mkhedruliEquivalent
        let result: Unicode.Scalar = switch script {
        case .mkhedruli: mkhedruli
        case .mtavruli: mkhedruli.mtavruliEquivalent
        case .asomtavruli: mkhedruli.asomtavruliEquivalent
        case .nuskhuri: mkhedruli.nuskhuriEquivalent
        case .latin, .cyrillic: self
        }
        return result.kartuliScript == script ? result : self
    }
}

extension StringProtocol {
    /// Converts the letters of every Georgian script to `script`. Letters without a form in `script`
    /// (for example U+10FC in Mtavruli), and everything that is not a Georgian letter, are unchanged.
    /// `.latin` and `.cyrillic` change nothing: for Latin use `kartuliRomanized()`.
    ///
    /// ყველა ქართული დამწერლობის ასოებს `script`-ში გადაიყვანს. ასოები, რომლებსაც `script`-ში ფორმა არ აქვს
    /// (მაგალითად U+10FC მთავრულში), და ყველაფერი, რაც ქართული ასო არ არის, უცვლელია.
    /// `.latin` და `.cyrillic` არაფერს ცვლის: ლათინურისთვის გამოიყენე `kartuliRomanized()`.
    ///
    /// ```swift
    /// "ᲗᲑᲘᲚᲘᲡᲘ".kartuliConverted(to: .mkhedruli)     // "თბილისი"
    /// "საქართველო".kartuliConverted(to: .mtavruli)    // "ᲡᲐᲥᲐᲠᲗᲕᲔᲚᲝ"
    /// "ქართველი".kartuliConverted(to: .asomtavruli)   // "ႵႠႰႧႥႤႪႨ"
    /// "ႵႠႰႧႥႤႪႨ".kartuliConverted(to: .mkhedruli)     // "ქართველი"
    /// ```
    ///
    /// - Parameter script: The Georgian script to write the letters in.
    ///   ქართული დამწერლობა, რომლითაც ასოები დაიწერება.
    /// - Returns: The converted string. / გადაყვანილი სტრიქონი.
    public func kartuliConverted(to script: KartuliScript) -> String {
        mapScalars { $0.converted(to: script) }
    }

    func mapScalars(_ transform: (Unicode.Scalar) -> Unicode.Scalar) -> String {
        var scalars = String.UnicodeScalarView()
        scalars.append(contentsOf: unicodeScalars.map(transform))
        return String(scalars)
    }
}
