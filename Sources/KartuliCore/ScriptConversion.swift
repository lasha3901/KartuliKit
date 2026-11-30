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
    public var mkhedruliEquivalent: Unicode.Scalar {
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
    public var mtavruliEquivalent: Unicode.Scalar {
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
    public var asomtavruliEquivalent: Unicode.Scalar {
        guard kartuliScript == .mkhedruli,
              let scalar = Unicode.Scalar(value - ScalarOffsets.mkhedruliStart + ScalarOffsets.asomtavruliStart),
              scalar.kartuliScript == .asomtavruli
        else { return self }
        return scalar
    }
}

extension StringProtocol {
    /// Converts Mkhedruli letters to Asomtavruli. Everything else is unchanged.
    ///
    /// მხედრულ ასოებს ასომთავრულად აქცევს. დანარჩენი უცვლელია.
    ///
    /// ```swift
    /// "ქართველი".mkhedruliToAsomtavruli()  // "ႵႠႰႧႥႤႪႨ"
    /// ```
    public func mkhedruliToAsomtavruli() -> String {
        mapScalars(\.asomtavruliEquivalent)
    }

    /// Converts Mtavruli letters to Mkhedruli. Everything else is unchanged.
    ///
    /// მთავრულ ასოებს მხედრულად აქცევს. დანარჩენი უცვლელია.
    ///
    /// ```swift
    /// "ᲗᲑᲘᲚᲘᲡᲘ".mtavruliToMkhedruli()  // "თბილისი"
    /// ```
    public func mtavruliToMkhedruli() -> String {
        mapScalars { $0.kartuliScript == .mtavruli ? $0.mkhedruliEquivalent : $0 }
    }

    /// Converts Mkhedruli letters to Mtavruli. Everything else is unchanged.
    ///
    /// მხედრულ ასოებს მთავრულად აქცევს. დანარჩენი უცვლელია.
    public func mkhedruliToMtavruli() -> String {
        mapScalars(\.mtavruliEquivalent)
    }

    /// Converts letters of every Georgian script (Mtavruli, Asomtavruli, Nuskhuri) to Mkhedruli.
    ///
    /// ყველა ქართული დამწერლობის ასოებს (მთავრული, ასომთავრული, ნუსხური) მხედრულად აქცევს.
    ///
    /// ```swift
    /// "ႵႠႰႧႥႤႪႨ".toMkhedruli()  // "ქართველი"
    /// ```
    public func toMkhedruli() -> String {
        mapScalars(\.mkhedruliEquivalent)
    }

    func mapScalars(_ transform: (Unicode.Scalar) -> Unicode.Scalar) -> String {
        var scalars = String.UnicodeScalarView()
        scalars.append(contentsOf: unicodeScalars.map(transform))
        return String(scalars)
    }
}
