// KartuliNumbers - numbers in Georgian words (vigesimal), ordinals, money, alphabetic numerals.
// KartuliNumbers - რიცხვები ქართული სიტყვებით (ოცობითი), რიგობითი, ფული, ანბანური რიცხვები.
//
// Every rule here was confirmed by a native speaker; see Tests/KartuliNumbersTests for examples.
// ყველა წესი დაადასტურა ქართულენოვანმა; მაგალითები იხ. Tests/KartuliNumbersTests-ში.

/// The largest number with Georgian words in this version: 999 999 999 999 (below a trillion).
/// ყველაზე დიდი რიცხვი, რომელსაც ეს ვერსია სიტყვებით წერს: 999 999 999 999 (ტრილიონამდე).
public let kartuliWordsRange: ClosedRange<Int> = -999_999_999_999...999_999_999_999
