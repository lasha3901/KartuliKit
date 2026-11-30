# KartuliKit v0.1 - API design / API დიზაინი

Status: **draft for review** / სტატუსი: **განსახილველი დრაფტი**

Legend / აღნიშვნები: ✅ implemented and tested / დაწერილი და დატესტილი,
📝 design only / მხოლოდ დიზაინი, ❓ needs a language decision from Lasha / საჭიროა Lasha-ს გადაწყვეტილება.

Principles / პრინციპები:

- Extensions on `StringProtocol`, so `String` and `Substring` both work. / extension-ები `StringProtocol`-ზე.
- Names are prefixed with `kartuli` only when they could clash with Foundation or SwiftUI (`kartuliUppercased`,
  `kartuliNormalized`). Clear domain names stay short (`romanized()`, `mixedScriptWords`).
  `kartuli` პრეფიქსი მხოლოდ იქ, სადაც Foundation-თან ან SwiftUI-სთან შეიძლება დაემთხვეს.
- No Foundation in Core, Casing, Translit, Numbers (Linux-friendly, fast). SwiftUI only behind `#if canImport(SwiftUI)`.
  Foundation-ის გარეშე; SwiftUI მხოლოდ `#if canImport(SwiftUI)`-ით.
- All types are `Sendable`. / ყველა ტიპი `Sendable`-ია.

---

## 1. KartuliCore ✅

```swift
public enum Script: String, Sendable, CaseIterable {
    case mkhedruli, mtavruli, asomtavruli, nuskhuri, latin, cyrillic
    var isGeorgian: Bool
}

extension Unicode.Scalar {
    var kartuliScript: Script?            // nil for digits, spaces, punctuation
    var mkhedruliEquivalent: Unicode.Scalar
    var mtavruliEquivalent: Unicode.Scalar
}

extension Character {
    var kartuliScript: Script?
    var isGeorgianLetter: Bool
}

extension StringProtocol {
    var kartuliScripts: Set<Script>        // "Hello გამარჯობა" → [.latin, .mkhedruli]
    var dominantKartuliScript: Script?
    var containsGeorgian: Bool
    var mixedScriptWords: [SubSequence]    // "ქუთaისი" (Latin a) is found

    func mtavruliToMkhedruli() -> String
    func mkhedruliToMtavruli() -> String
    func toMkhedruli() -> String           // also Asomtavruli and Nuskhuri

    func kartuliNormalized(_ options: NormalizationOptions = .default) -> String
}

public struct NormalizationOptions: OptionSet {
    static let mtavruliToMkhedruli, khutsuriToMkhedruli, removeInvisibles, collapseWhitespace
    static let `default`: [.mtavruliToMkhedruli, .removeInvisibles]
}
```

Notes / შენიშვნები:

- Script ranges come from Unicode (Georgian, Georgian Extended, Georgian Supplement).
  All four Georgian scripts share one letter order, so conversion is by offset; this is Unicode data, not a language rule.
  დიაპაზონები Unicode-იდან; გადაყვანა ოფსეტით, ეს Unicode-ის მონაცემია და არა ენობრივი წესი.
- `mixedScriptWords` also reports `iPhone-ის`. That is on purpose: the linter (v0.2) will have an allow-list for brands.
  `mixedScriptWords` აჩვენებს `iPhone-ის`-საც; linter-ში (v0.2) ბრენდებისთვის იქნება allow-list.
- Later (v0.2, KartuliSearch): Latin/Cyrillic look-alike map (`a`/`а`) for "confusable" detection.

## 2. KartuliCasing ✅

```swift
public enum GeorgianUppercasing: Sendable { case preserve, mtavruli }

extension StringProtocol {
    func kartuliUppercased(georgian: GeorgianUppercasing = .mtavruli) -> String
    func kartuliLowercased() -> String     // Mtavruli → Mkhedruli
    var containsMtavruli: Bool
}

// SwiftUI (iOS 15+, macOS 12+)
struct KartuliText: View {                 // reads \.textCase, applies kartuliUppercased
    init(verbatim: String)
    init<S: StringProtocol>(_ content: S)
    init(localized: String.LocalizationValue)
}
extension View {
    func georgianUppercasing(_ mode: GeorgianUppercasing) -> some View
}
```

```swift
"Save შენახვა".kartuliUppercased()                     // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
"Save შენახვა".kartuliUppercased(georgian: .preserve)  // "SAVE შენახვა"
KartuliText("შენახვა Save").textCase(.uppercase).georgianUppercasing(.preserve)   // "შენახვა SAVE"
```

Why a view and not a modifier: SwiftUI's `Text` applies `.textCase` itself and a modifier cannot change
the string inside an existing `Text`. `KartuliText` reads the same environment value, so it works inside
List section headers that are uppercased by default.
რატომ view და არა modifier: modifier ვერ ცვლის არსებული `Text`-ის სტრიქონს. `KartuliText` იმავე environment-ს
კითხულობს, ამიტომ List-ის სექციის სათაურებშიც მუშაობს.

## 3. KartuliTranslit

### 3.1 National romanization (2002) ✅

```swift
public struct Romanization: Sendable {
    enum EjectiveMark { case apostrophe, typographicApostrophe, none }
    var ejectiveMark: EjectiveMark
    static let national                    // default, no ejective marks: "tsqaltubo"
    static let nationalWithApostrophes     // as published: "ts'q'alt'ubo"
    func latin(for letter: Unicode.Scalar) -> String?
}

extension StringProtocol {
    func romanized(_ romanization: Romanization = .national) -> String
}
```

Source / წყარო: UNGEGN report on Georgian romanization (the 2002 National System, Presidential Decree No. 109 of
24 February 2011; BGN/PCGN since 2009). Table: ა a, ბ b, გ g, დ d, ე e, ვ v, ზ z, თ t, ი i, კ k', ლ l, მ m, ნ n,
ო o, პ p', ჟ zh, რ r, ს s, ტ t', უ u, ფ p, ქ k, ღ gh, ყ q', შ sh, ჩ ch, ც ts, ძ dz, წ ts', ჭ ch', ხ kh, ჯ j, ჰ h.

### 3.2 Keyboard layout fix ✅

```swift
public enum KeyboardLayout { case georgianQWERTY }
public enum LayoutConversion { case latinToGeorgian, georgianToLatin }

extension StringProtocol {
    func convertingKeyboardLayout(_ conversion: LayoutConversion,
                                  layout: KeyboardLayout = .georgianQWERTY) -> String
}
"gamarjoba".convertingKeyboardLayout(.latinToGeorgian)  // "გამარჯობა"
```

Mapping: the 26 lowercase keys + Shift on R W T S J Z C (ღ ჭ თ შ ჟ ძ ჩ), the same on macOS and iOS (confirmed by Lasha). Other Shift + letter keys are read as the unshifted letter.

### 3.3 Informal Latin → Georgian 📝 (postponed / გადადებულია)

Chat-style Latin ("gamarjoba", "rogor xar"). Lasha: it needs a Georgian word list, because `kudi` can be
both ქუდი and კუდი. **Requirement:** find a base Georgian word list (with a license that allows Apache-2.0
redistribution) and rank candidates by it. Not in v0.1.
ჩატის ლათინური. Lasha: საჭიროა ქართული სიტყვების ბაზა, რადგან `kudi` შეიძლება იყოს ქუდიც და კუდიც.
**მოთხოვნა:** ძირითადი სიტყვების ბაზა (ლიცენზიით, რომელიც Apache-2.0-თან თავსებადია). v0.1-ში არ შედის.

```swift
public struct InformalTransliteration: Sendable {
    init(wordList: GeorgianWordList)
    func georgian(from latin: String) -> String               // best guess
    func candidates(for latin: String, limit: Int = 5) -> [String]
}
```

## 4. KartuliNumbers ✅

```swift
extension BinaryInteger {
    var kartuliWords: String?              // 21 → "ოცდაერთი", -5 → "მინუს ხუთი"; |n| < 10¹⁵
    var kartuliOrdinalWords: String?       // 1 → "პირველი", 21 → "ოცდამეერთე", 2000 → "მეორიათასე"
    var kartuliOrdinalShort: String?       // "1-ლი", "მე-2", "21-ე"
    func georgianAlphabeticNumeral(_ script: AlphabeticNumeralScript = .mkhedruli) -> String?  // 2026 → "ცკვ"
}

public enum AlphabeticNumeralScript { case mkhedruli, asomtavruli }

public struct Money: Sendable, Hashable {
    enum Currency { case lari, dollar, euro }  // ლარი/თეთრი, დოლარი/ცენტი, ევრო/ცენტი
    init(minorUnits: Int, currency: Currency)
    init(_ major: Int, _ minor: Int = 0, _ currency: Currency)
    func kartuliWords(includeZeroMajor: Bool = false, includeZeroMinor: Bool = false) -> String?
}
Money(5, 30, .lari).kartuliWords()   // "ხუთი ლარი და ოცდაათი თეთრი"
Money(5, 0, .lari).kartuliWords()    // "ხუთი ლარი"
Money(0, 30, .lari).kartuliWords()   // "ოცდაათი თეთრი"
```

Why `minorUnits: Int` and not `Decimal`: no Foundation, no rounding surprises.
რატომ `Int` და არა `Decimal`: Foundation-ის გარეშე და დამრგვალების სიურპრიზების გარეშე.

Confirmed rules (Lasha) / დადასტურებული წესები:

| | |
|---|---|
| 0-19 | ნული, ერთი ... ათი, თერთმეტი ... ცხრამეტი |
| 20-99 | ოცი, ოცდაერთი, ოცდათხუთმეტი, ორმოცი, სამოცი, ოთხმოცი, ოთხმოცდაცხრამეტი |
| 100+ | ასი, ას ერთი, ორასი, ათასი, ათას ცხრაას ოთხმოცდახუთი, ორი ათასი, მილიონი, მილიარდი, ტრილიონი |
| ordinals | პირველი, მეორე, ოცდამეერთე, მეასე, ას პირველი, მეათასე, მეორიათასე, მესამიათასე, მეოცდაერთიათასე, მემილიონე, მეორიმილიონე |
| short | 1-ლი, მე-2, 21-ე (not მე-21), 101-ე (101-ლი is also correct) |
| money | a zero part (lari or tetri) is omitted by default; `includeZeroMajor` / `includeZeroMinor` show it |
| alphabetic | Mkhedruli default, Asomtavruli option; 1...10 000 (ა ... ჵ) is enough; no karagma |

---

## Decisions / გადაწყვეტილებები ✅

- **T1.** Romanization without apostrophes by default (`tsqaltubo`); `.nationalWithApostrophes` adds them.
- **T2.** Apostrophe: ASCII `'`.
- **T4.** Mtavruli is never used for a first letter only. A whole word or phrase is written in Mtavruli for emphasis
  (headings): ᲗᲑᲘᲚᲘᲡᲘ. So Mtavruli → whole word uppercase Latin (`TBILISI`); no "Tbilisi" form from Mtavruli.
  მთავრული მხოლოდ პირველ ასოზე არ გამოიყენება; მთლიანი სიტყვა ან ფრაზა - გამოსაკვეთად (სათაურები).
- **T5.** Shift: რ→ღ, წ→ჭ, ტ→თ, ს→შ, ჯ→ჟ, ზ→ძ, ც→ჩ, the same on macOS and iOS.
- **T6.** Informal translit needs a word list; postponed (see 3.3).
- **T3.** No Georgian letter may remain in Latin output. Archaic letters follow pronunciation; a letter without its own
  sound is dropped. ⚠️ Provisional, to be verified: ჱ ey, ჲ y, ჳ w, ჴ q, ჵ o, ჶ f, ჷ e, ჹ g, ჼ n; ჸ ჺ ჽ ჾ ჿ dropped.
  Asomtavruli and Nuskhuri are romanized like Mkhedruli.
  ლათინურ შედეგში ქართული ასო არ რჩება. არქაული ასოები გამოთქმით; ⚠️ წინასწარია, გადასამოწმებელი.
- **N1-N5.** See the table above.

- **C1.** `kartuliUppercased()` gives Mtavruli by default (same as `uppercased()`): when Latin is uppercased,
  Georgian is too. `.preserve` keeps Mkhedruli (fonts without Mtavruli, labels the system uppercases).
  ნაგულისხმევად მთავრული; `.preserve` მხედრულს ტოვებს.
- **C2.** Unicode has Nuskhuri (Georgian Supplement, U+2D00-U+2D2D) as the lowercase pair of Asomtavruli
  (U+10A0-U+10CD), so Khutsuri keeps Unicode casing: ⴀ ↔ Ⴀ. / ნუსხური Unicode-შია, ხუცური Unicode-ის რეგისტრით.
- **N5c.** Alphabetic numerals are written without karagma. / ანბანური რიცხვები ქარაგმის გარეშე.
- **N6.** ტრილიონი added; the maximum is 999 999 999 999 999. / ტრილიონი დაემატა.

## Open questions / ღია კითხვები

None for v0.1. / v0.1-ისთვის არ არის.
