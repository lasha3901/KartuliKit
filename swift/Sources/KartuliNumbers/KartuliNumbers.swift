// KartuliNumbers - numbers in Georgian words (vigesimal), ordinals, money, alphabetic numerals.
// KartuliNumbers - რიცხვები ქართული სიტყვებით (ოცობითი), რიგობითი, ფული, ანბანური რიცხვები.
//
// Every rule here was confirmed by a native speaker; see Tests/KartuliNumbersTests for examples.
// ყველა წესი დაადასტურა ქართულენოვანმა; მაგალითები იხ. Tests/KartuliNumbersTests-ში.

/// Numbers with Georgian words in this version: up to 999 999 999 999 999 (below a thousand trillion).
/// რიცხვები, რომლებსაც ეს ვერსია სიტყვებით წერს: 999 999 999 999 999-მდე (ათას ტრილიონამდე).
public let kartuliWordsRange: ClosedRange<Int> = -GeorgianNumerals.maximum...GeorgianNumerals.maximum

/// How a number is written in a phrase: `Date.kartuliRelative(numbers:)`, `kartuliCounted(_:_:numbers:)`.
/// როგორ იწერება რიცხვი ფრაზაში: `Date.kartuliRelative(numbers:)`, `kartuliCounted(_:_:numbers:)`.
public enum KartuliNumberStyle: Sendable, Hashable, CaseIterable {
    /// Digits: „5 წუთის წინ“, „5 ფაილში“ (default / ნაგულისხმევი).
    case digits
    /// Words: „ხუთი წუთის წინ“, „ხუთ ფაილში“. / სიტყვებით.
    case words
}
