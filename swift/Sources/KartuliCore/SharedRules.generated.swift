// Generated from rules/data/core/scripts.json by swift/Tools/RulesGenerator.
// Do not edit: change the JSON and run `swift run --package-path swift/Tools/RulesGenerator rules-generator`.
// გენერირებულია swift/Tools/RulesGenerator-ით. არ შეცვალო: შეცვალე JSON და გაუშვი ზემოთ მოცემული ბრძანება.

extension Unicode.Scalar {
    /// The script whose Unicode range holds this scalar. Latin and Cyrillic still need a letter check.
    /// დამწერლობა, რომლის Unicode დიაპაზონშიც არის ეს სიმბოლო. ლათინურსა და კირილიცას ასოს შემოწმებაც სჭირდება.
    var scriptRange: KartuliScript? {
        switch value {
        case 0x10D0...0x10FA, 0x10FD...0x10FF: .mkhedruli
        case 0x1C90...0x1CBA, 0x1CBD...0x1CBF: .mtavruli
        case 0x10A0...0x10C5, 0x10C7, 0x10CD: .asomtavruli
        case 0x2D00...0x2D25, 0x2D27, 0x2D2D: .nuskhuri
        case 0x0041...0x005A, 0x0061...0x007A, 0x00C0...0x00D6, 0x00D8...0x00F6, 0x00F8...0x024F, 0x1E00...0x1EFF, 0xFF21...0xFF3A, 0xFF41...0xFF5A: .latin
        case 0x0400...0x052F, 0x1C80...0x1C88, 0x2DE0...0x2DFF, 0xA640...0xA69F: .cyrillic
        default: nil
        }
    }
}

extension String {
    /// Invisible characters removed by normalization. / ნორმალიზაციის მიერ წაშლილი უხილავი სიმბოლოები.
    static let invisibles: Set<UInt32> = [0x200B, 0x200C, 0x200D, 0x2060, 0xFEFF, 0x00AD]
}
