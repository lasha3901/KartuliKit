// Fixing text typed with the wrong keyboard layout.
// არასწორ კლავიატურის განლაგებაზე აკრეფილი ტექსტის გასწორება.
//
// Example: the user meant "გამარჯობა" but the English layout was active, so they typed "gamarjoba".
// მაგალითი: მომხმარებელს უნდოდა „გამარჯობა“, მაგრამ ინგლისური განლაგება იყო ჩართული და აკრიფა "gamarjoba".

import KartuliCore

/// A Georgian keyboard layout. Internal until a second layout exists: a new case would break `switch` in apps.
/// ქართული კლავიატურის განლაგება. შიდაა, სანამ მეორე განლაგება გაჩნდება: ახალი case აპების `switch`-ს გატეხავდა.
enum KeyboardLayout: Sendable, Hashable, CaseIterable {
    /// The standard phonetic layout on top of US QWERTY, the same on macOS and iOS.
    /// Shift gives a different letter on seven keys: R ღ, W ჭ, T თ, S შ, J ჟ, Z ძ, C ჩ.
    ///
    /// სტანდარტული ფონეტიკური განლაგება US QWERTY-ზე, ერთნაირი macOS-ზე და iOS-ზე.
    /// Shift სხვა ასოს შვიდ კლავიშზე იძლევა: R ღ, W ჭ, T თ, S შ, J ჟ, Z ძ, C ჩ.
    case georgianQWERTY

    // Tables `unshifted` and `shifted`: SharedRules.generated.swift, from
    // `rules/data/translit/keyboard-georgian-qwerty.json`.
    // ცხრილები: SharedRules.generated.swift, `rules/data/translit/keyboard-georgian-qwerty.json`-იდან.

    /// Latin key → Georgian letter. / ლათინური კლავიში → ქართული ასო.
    func georgian(forKey key: Character) -> Character? {
        if let letter = Self.shifted[key] { return letter }
        if let letter = Self.unshifted[key] { return letter }
        // Shift + a key without its own shifted letter: treated as the unshifted letter.
        // Shift + კლავიში, რომელსაც საკუთარი Shift-ასო არ აქვს: ითვლება Shift-ის გარეშე ასოდ.
        if key.isUppercase, let lower = key.lowercased().first { return Self.unshifted[lower] }
        return nil
    }

    /// Georgian letter → the Latin key that types it. / ქართული ასო → ლათინური კლავიში, რომლითაც იკრიფება.
    func key(forGeorgian letter: Character) -> Character? {
        Self.reverse[letter]
    }

    private static let reverse: [Character: Character] = {
        var map: [Character: Character] = [:]
        for (key, letter) in unshifted { map[letter] = key }
        for (key, letter) in shifted { map[letter] = key }
        return map
    }()
}

/// The direction of a keyboard layout fix. / კლავიატურის გასწორების მიმართულება.
public enum KartuliLayoutConversion: Sendable, Hashable {
    /// Text typed on the Latin layout that was meant to be Georgian: `gamarjoba` → `გამარჯობა`.
    /// ლათინურ განლაგებაზე აკრეფილი ქართული: `gamarjoba` → `გამარჯობა`.
    case latinToGeorgian
    /// Text typed on the Georgian layout that was meant to be Latin: `ჰელლო` → `hello`.
    /// ქართულ განლაგებაზე აკრეფილი ლათინური: `ჰელლო` → `hello`.
    case georgianToLatin
}

extension StringProtocol {
    /// Re-types the string as if the other keyboard layout had been active.
    /// Characters without a key in the layout (digits, punctuation, spaces) are unchanged.
    ///
    /// სტრიქონს ისე აკრეფს, თითქოს მეორე განლაგება ყოფილიყო ჩართული.
    /// სიმბოლოები, რომლებსაც განლაგებაში კლავიში არ აქვს (ციფრები, პუნქტუაცია, ჰარი), უცვლელია.
    ///
    /// ```swift
    /// "gamarjoba".kartuliKeyboardLayoutFixed(.latinToGeorgian)  // "გამარჯობა"
    /// "Tbilisi".kartuliKeyboardLayoutFixed(.latinToGeorgian)    // "თბილისი"
    /// "ჰელლო".kartuliKeyboardLayoutFixed(.georgianToLatin)      // "hello"
    /// ```
    ///
    /// This is a key-by-key mapping, not transliteration: `chemi` becomes `ცჰემი`.
    /// For informal Latin spelling see the planned `InformalTransliteration`.
    ///
    /// ეს კლავიშ-კლავიშ გადაყვანაა და არა ტრანსლიტერაცია: `chemi` ხდება `ცჰემი`.
    /// არაფორმალური ლათინურისთვის იხილე დაგეგმილი `InformalTransliteration`.
    ///
    /// - Parameter conversion: The direction of the fix. / გასწორების მიმართულება.
    /// - Returns: The re-typed string. / თავიდან აკრეფილი სტრიქონი.
    public func kartuliKeyboardLayoutFixed(
        _ conversion: KartuliLayoutConversion
    ) -> String {
        let layout = KeyboardLayout.georgianQWERTY
        var result = ""
        for character in self {
            let mapped: Character? = switch conversion {
            case .latinToGeorgian: layout.georgian(forKey: character)
            case .georgianToLatin: layout.key(forGeorgian: character)
            }
            result.append(mapped ?? character)
        }
        return result
    }
}
