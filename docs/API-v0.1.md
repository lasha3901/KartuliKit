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
    func kartuliUppercased(georgian: GeorgianUppercasing = .preserve) -> String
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
"Save შენახვა".kartuliUppercased()        // "SAVE შენახვა"
KartuliText("შენახვა Save").textCase(.uppercase)   // "შენახვა SAVE"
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

### 3.3 Informal Latin → Georgian 📝 ❓

Chat-style Latin ("gamarjoba", "rogor xar", "chemi", "kartuli"). Ambiguous by nature, so the API returns
ranked candidates and a best guess.
ჩატის ლათინური. ბუნებით ორაზროვანია, ამიტომ API აბრუნებს რანჟირებულ ვარიანტებს და საუკეთესო ვარაუდს.

```swift
public struct InformalTransliteration: Sendable {
    static let `default`: InformalTransliteration
    func georgian(from latin: String) -> String               // best guess
    func candidates(for latin: String, limit: Int = 5) -> [String]
}
extension StringProtocol {
    func fromInformalLatin() -> String
}
```

The heuristic needs rules from Lasha (question T6) and probably a small frequency list.
I will not write it until the rules are agreed.
ჰევრისტიკას სჭირდება Lasha-ს წესები (კითხვა T6); მანამდე კოდს არ დავწერ.

## 4. KartuliNumbers 📝 ❓

```swift
extension BinaryInteger {
    var kartuliWords: String               // 21 → "ოცდაერთი"
    var kartuliOrdinalWords: String        // 1 → "პირველი", 21 → "ოცდამეერთე"
    var kartuliOrdinalShort: String        // 1 → "1-ლი", 5 → "მე-5"  ❓ N3
    var georgianAlphabeticNumeral: String? // 1...? → "ა", "ი", "რ" ❓ N5
}

public struct Money: Sendable, Hashable {
    public enum Currency: Sendable { case lari, dollar, euro }   // ❓ N4
    init(minorUnits: Int, currency: Currency)                   // 530 → 5.30
    init(major: Int, minor: Int = 0, currency: Currency)
    var kartuliWords: String               // "ხუთი ლარი და ოცდაათი თეთრი" ❓ N4
}
```

Why `minorUnits: Int` and not `Decimal`: no Foundation, no rounding surprises. A `Decimal` convenience can live
in KartuliFormat (v0.3).
რატომ `Int` და არა `Decimal`: Foundation-ის გარეშე და დამრგვალების სიურპრიზების გარეშე.

Vigesimal structure I plan to implement (please confirm, N1): / ოცობითი სისტემა, რომელსაც ვგეგმავ (დაადასტურე, N1):

| n | words |
|---|---|
| 0 | ნული |
| 1-10 | ერთი, ორი, სამი, ოთხი, ხუთი, ექვსი, შვიდი, რვა, ცხრა, ათი |
| 11-19 | თერთმეტი, თორმეტი, ცამეტი, თოთხმეტი, თხუთმეტი, თექვსმეტი, ჩვიდმეტი, თვრამეტი, ცხრამეტი |
| 20, 40, 60, 80 | ოცი, ორმოცი, სამოცი, ოთხმოცი |
| 21, 35, 99 | ოცდაერთი, ოცდათხუთმეტი, ოთხმოცდაცხრამეტი |
| 100, 200, 900 | ასი, ორასი, ცხრაასი |
| 101, 1985 | ას ერთი, ათას ცხრაას ოთხმოცდახუთი |
| 1000, 2000 | ათასი, ორი ათასი |
| 10⁶, 10⁹ | მილიონი, მილიარდი |

---

## Open questions / ღია კითხვები ❓

### Casing / რეგისტრი

- **C1.** ნაგულისხმევი `.preserve` (uppercase-ისას მხედრული უცვლელი). სწორია? არის შემთხვევა, სადაც მთავრული
  ნაგულისხმევად გინდა (მაგალითად სათაურები)?
- **C2.** ხუცური: ნუსხური ↔ ასომთავრული Unicode-ში რეგისტრის წყვილია (`"ⴀ".uppercased()` = `"Ⴀ"`). ასე დავტოვოთ?

### Translit / ტრანსლიტერაცია

- **T1.** ✅ გადაწყდა: ნაგულისხმევად აპოსტროფების გარეშე (`tsqaltubo`), აპოსტროფით - `.nationalWithApostrophes`.
- **T2.** აპოსტროფის სიმბოლო: ASCII `'` თუ `’` (U+2019)? ახლა: ASCII.
- **T3.** არქაული ასოები (ჱ ჲ ჳ ჴ ჵ ჶ ჷ ჸ ჹ ჺ): ეროვნულ სისტემაში არ არის. ახლა უცვლელად რჩება. გადავიყვანოთ რამეში?
- **T4.** მთავრული → UPPERCASE ლათინური (`ᲗᲑᲘᲚᲘᲡᲘ` → `TBILISI`). სწორია? საჭიროა `Tbilisi` ფორმა (პირველი ასო დიდი)?
- **T5.** ✅ გადაწყდა: Shift მხოლოდ რ→ღ, წ→ჭ, ტ→თ, ს→შ, ჯ→ჟ, ზ→ძ, ც→ჩ; ერთნაირია macOS-ზე და iOS-ზე.
- **T6.** არაფორმალური ლათინური: რომელი წესები გინდა? მაგალითად `t` → თ თუ ტ, `k` → ქ თუ კ, `p` → ფ თუ პ,
  `ch` → ჩ თუ ჭ, `ts` → ც თუ წ, `q` → ქ თუ ყ, `x`/`kh` → ხ, `gh`/`R` → ღ, `w` → წ, ციფრები (`4` = ჩ?) და სხვა.

### Numbers / რიცხვები

- **N1.** ზემოთ მოცემული ცხრილი სწორია? განსაკუთრებით: „ას ერთი“ (და არა „ასერთი“), „ათასი“ / „ორი ათასი“,
  „ერთი მილიონი“ თუ „მილიონი“, უარყოფითი რიცხვი („მინუს ხუთი“?).
- **N2.** რიგობითი: 100 → „მეასე“, 101 → „ას პირველი“, 1000 → „მეათასე“, 2000 → „ორი ათასე“ თუ „მეორეათასე“?
- **N3.** მოკლე რიგობითი: „1-ლი“, „მე-2“, „მე-21“? სხვა ფორმები („21-ე“)?
- **N4.** ფული: „ხუთი ლარი და ოცდაათი თეთრი“? 0 თეთრი გამოვტოვოთ („ხუთი ლარი“)? დოლარი/ცენტი, ევრო/ცენტი?
  სხვა ვალუტა v0.1-ში?
- **N5.** ძველი ანბანური რიცხვები: ა=1 ... ი=10, კ=20 ... რ=100 ... ჩ=1000 ... ჵ=10000. რა დიაპაზონი გინდა,
  მხედრულით თუ ასომთავრულით, და ქარაგმის ნიშნით თუ მის გარეშე?
