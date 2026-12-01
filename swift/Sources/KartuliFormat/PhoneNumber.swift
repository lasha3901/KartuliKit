// Georgian phone numbers: „+995 555 12 34 56“, „032 2 12 34 56“.
// ქართული ტელეფონის ნომრები: „+995 555 12 34 56“, „032 2 12 34 56“.

/// A Georgian phone number, read from what a person typed.
///
/// Accepted: with or without `+995`, `995` or `00995`; spaces, dashes, brackets and dots; landlines with or
/// without the leading `0`. Output never has dashes. Rejected: letters, a wrong number of digits, numbers that are neither mobile
/// (starting with 5) nor landline (area codes starting with 3 or 4).
///
/// ქართული ტელეფონის ნომერი, ადამიანის აკრეფილიდან წაკითხული.
///
/// მიიღება: `+995`, `995`, `00995`-ით ან მის გარეშე; ჰარები, ტირეები, ფრჩხილები და წერტილები; სტაციონარული
/// `0`-ით ან მის გარეშე. გამოსავალში ტირე არასდროს არის. უარყოფილია: ასოები, ციფრების არასწორი რაოდენობა, ნომრები, რომლებიც არც
/// მობილურია (5-ით იწყება) და არც სტაციონარული (კოდი 3-ით ან 4-ით იწყება).
///
/// ```swift
/// KartuliPhoneNumber("555123456")?.formatted()            // "+995 555 12 34 56"
/// KartuliPhoneNumber("00995 555 12 34 56")?.formatted(.local)  // "555 12 34 56"
/// KartuliPhoneNumber("0322123456")?.formatted()           // "+995 32 2 12 34 56"
/// KartuliPhoneNumber("555-12-34-56")?.formatted()         // "+995 555 12 34 56"
/// ```
public struct KartuliPhoneNumber: Sendable, Hashable, CustomStringConvertible {
    /// Mobile or landline. / მობილური ან სტაციონარული.
    public enum Kind: Sendable, Hashable, CaseIterable {
        /// Mobile, starts with 5: „555 12 34 56“. / მობილური, 5-ით იწყება.
        case mobile
        /// Landline, area code starts with 3 or 4: „032 2 12 34 56“. / სტაციონარული, კოდი 3-ით ან 4-ით იწყება.
        case landline
    }

    /// How the number is written. / როგორ იწერება ნომერი.
    public enum Style: Sendable, Hashable, CaseIterable {
        /// With the country code: „+995 555 12 34 56“, „+995 32 2 12 34 56“.
        /// ქვეყნის კოდით: „+995 555 12 34 56“, „+995 32 2 12 34 56“.
        case international
        /// Inside Georgia, landlines with 0: „555 12 34 56“, „032 2 12 34 56“.
        /// საქართველოს შიგნით, სტაციონარული 0-ით: „555 12 34 56“, „032 2 12 34 56“.
        case local
    }

    /// The 9 digits without the country code. / 9 ციფრი ქვეყნის კოდის გარეშე.
    public let nationalNumber: String
    /// Mobile or landline. / მობილური ან სტაციონარული.
    public let kind: Kind
    /// The landline area code (`32` Tbilisi, `422` Batumi), `nil` for mobiles.
    /// სტაციონარულის კოდი (`32` თბილისი, `422` ბათუმი), მობილურისთვის `nil`.
    public let areaCode: String?

    /// Reads a phone number from what a person typed, or returns `nil` if it is not a Georgian number.
    /// კითხულობს ადამიანის აკრეფილ ნომერს, ან აბრუნებს `nil`-ს, თუ ქართული ნომერი არ არის.
    ///
    /// ```swift
    /// KartuliPhoneNumber("+995 (555) 12-34-56")?.kind  // .mobile
    /// KartuliPhoneNumber("0422 27 12 34")?.areaCode    // "422"
    /// KartuliPhoneNumber("12345")                      // nil
    /// ```
    ///
    /// - Parameter text: The number as typed. / ნომერი, როგორც აკრიფეს.
    public init?(_ text: String) {
        var digits = ""
        var sawPlus = false
        for character in text {
            if let ascii = character.asciiValue, (48...57).contains(ascii) {
                digits.append(character)
            } else if character == "+", digits.isEmpty, !sawPlus {
                sawPlus = true
            } else if character == " " || character == "\u{00A0}" || character == "(" || character == ")" || character == "." || character == "-" {
                continue
            } else {
                return nil
            }
        }
        if digits.hasPrefix("00995") {
            guard !sawPlus else { return nil }
            digits.removeFirst(5)
        } else if digits.hasPrefix("995") && digits.count == 12 {
            digits.removeFirst(3)
        } else if sawPlus {
            return nil
        }
        if digits.count == 10, digits.hasPrefix("0"), let second = digits.dropFirst().first, second == "3" || second == "4" {
            digits.removeFirst()
        }
        guard digits.count == 9, let first = digits.first else { return nil }
        switch first {
        case "5":
            kind = .mobile
            areaCode = nil
        case "3", "4":
            kind = .landline
            areaCode = digits.hasPrefix("32") ? "32" : String(digits.prefix(3))
        default:
            return nil
        }
        nationalNumber = digits
    }

    /// The number with spaces, never with dashes.
    /// ნომერი ჰარებით, ტირეების გარეშე.
    ///
    /// ```swift
    /// KartuliPhoneNumber("0422271234")?.formatted()        // "+995 422 27 12 34"
    /// KartuliPhoneNumber("0422271234")?.formatted(.local)  // "0422 27 12 34"
    /// ```
    ///
    /// - Parameter style: International or local. Default ``Style/international``.
    ///   საერთაშორისო ან ადგილობრივი. ნაგულისხმევად ``Style/international``.
    /// - Returns: The number as text. / ნომერი ტექსტად.
    public func formatted(_ style: Style = .international) -> String {
        let sizes: [Int] = switch (kind, areaCode?.count) {
        case (.landline, 2?): Self.groups.landlineTwoDigitArea
        case (.landline, _): Self.groups.landlineThreeDigitArea
        case (.mobile, _): Self.groups.mobile
        }
        var rest = Substring(nationalNumber)
        let body = sizes.map { size in
            defer { rest = rest.dropFirst(size) }
            return String(rest.prefix(size))
        }.joined(separator: " ")
        switch style {
        case .international: return "+995 " + body
        case .local: return kind == .landline ? "0" + body : body
        }
    }

    /// The number for links and dialing: `+995555123456`. / ნომერი ბმულებისა და დარეკვისთვის.
    public var e164: String { "+995" + nationalNumber }

    /// The international form, „+995 555 12 34 56“. / საერთაშორისო ფორმა.
    public var description: String { formatted() }

    // Digit groups (`groups`): SharedRules.generated.swift, from `rules/data/format/phone-number.json`.
    // ციფრების ჯგუფები: SharedRules.generated.swift, `rules/data/format/phone-number.json`-იდან.
}
