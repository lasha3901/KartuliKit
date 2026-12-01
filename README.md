# KartuliKit

**Georgian language support for Swift.** Script detection, casing without unwanted Mtavruli,
official romanization, keyboard layout fixes, and (soon) numbers in words, dates, grammar
and a linter for your `.xcstrings`.

**ქართული ენის მხარდაჭერა Swift-ისთვის.** [ქართული სექცია ↓](#ქართულად)

> [!WARNING]
> **Experimental.** KartuliKit is below 1.0. The API can change in any minor release.
>
> **ექსპერიმენტული.** 1.0-მდე API შეიძლება შეიცვალოს ნებისმიერ minor ვერსიაში.

- Swift 6, Swift Package Manager, **zero dependencies**
- iOS 15+, macOS 12+, Linux
- One target per module: import only what you need
- Every language rule has tests with real Georgian examples
- Apache-2.0

## Installation

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/lasha3901/KartuliKit.git", from: "0.3.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "KartuliCasing", package: "KartuliKit"),
        .product(name: "KartuliTranslit", package: "KartuliKit"),
    ]),
]
```

## Modules

| Module | What it does | Status |
|---|---|---|
| `KartuliCore` | Script detection (Mkhedruli, Mtavruli, Asomtavruli, Nuskhuri, Latin, Cyrillic), mixed-script words, normalization | v0.1 |
| `KartuliCasing` | Uppercasing with control over Mtavruli, SwiftUI `KartuliText` | v0.1 |
| `KartuliTranslit` | National romanization (2002), keyboard layout fix, informal Latin → Georgian | v0.1 |
| `KartuliNumbers` | Numbers in words (vigesimal), ordinals, money, alphabetic numerals | v0.1 |
| `KartuliSearch` | Search normalization (`tbilisi` = `თბილისი`), keyboard layout, prefix and typo-tolerant matching | v0.2 |
| `KartuliTypography` | „Quotes“, word count, issues for the linter | v0.2 |
| `KartuliLint`, `kartuli-lint` | Checks `.xcstrings` / `.strings`: glossary, quotes, mixed scripts, untranslated strings, placeholders, em dash (opt-in) | v0.2 (CLI), v0.3 (build and command plugins) |
| `KartuliDates` | Month and weekday forms, „2026 წლის 30 ნოემბერი“, relative time, durations | v0.3 |
| `KartuliFormat` | Prices „1 234.50 ₾“, phone numbers „+995 555 12 34 56“ | v0.3 |
| `KartuliGrammar` | Noun cases and postpositions (ფაილში, მანქანის), number + noun, iPhone-ზე | v0.4, in progress |
| `KartuliUI` | Font fallback, line height, language switcher (optional) | v1.0 |

## Quick tour

### Casing: Mtavruli when you want it

Since Unicode 11, `"შენახვა".uppercased()` returns `"ᲨᲔᲜᲐᲮᲕᲐ"` (Mtavruli). Mtavruli is used for whole
words or phrases to emphasize them (headings), never for a first letter only. Uppercasing gives Mtavruli
by default; `.preserve` keeps Mkhedruli when a font has no Mtavruli or the UI uppercases labels by itself.

```swift
import KartuliCasing

"Save შენახვა".kartuliUppercased()                       // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
"Save შენახვა".kartuliUppercased(georgian: .preserve)    // "SAVE შენახვა"

// SwiftUI: keep Mkhedruli where the system uppercases labels (List section headers, buttons)
KartuliText("შენახვა Save")
    .textCase(.uppercase)
    .kartuliUppercasing(.preserve)                      // "შენახვა SAVE"
```

### Romanization: National System (2002)

```swift
import KartuliTranslit

"თბილისი".kartuliRomanized()                                    // "tbilisi"
"წყალტუბო".kartuliRomanized()                                   // "tsqaltubo"
"წყალტუბო".kartuliRomanized(.nationalWithApostrophes)           // "ts'q'alt'ubo"
```

### Wrong keyboard layout

```swift
"gamarjoba".kartuliKeyboardLayoutFixed(.latinToGeorgian)  // "გამარჯობა"
"ჰელლო".kartuliKeyboardLayoutFixed(.georgianToLatin)      // "hello"
```

### Numbers

```swift
import KartuliNumbers

21.kartuliWords                                          // "ოცდაერთი"
1985.kartuliWords                                        // "ათას ცხრაას ოთხმოცდახუთი"
21.kartuliOrdinalWords                                   // "ოცდამეერთე"
21.kartuliOrdinalShort                                   // "21-ე"
KartuliMoney(5, 30, .lari).words()                       // "ხუთი ლარი და ოცდაათი თეთრი"
2026.kartuliAlphabeticNumeral()                         // "ცკვ"
```

### Dates

```swift
import KartuliDates

KartuliMonth.november.name(.genitive)                    // "ნოემბრის"
date.kartuliFormatted(includesTime: true)                // "2026 წლის 30 ნოემბერი, 14:30"
date.kartuliRelative(to: now)                            // "5 წუთის წინ"
kartuliDuration(seconds: 3930)                           // "1 საათი, 5 წუთი და 30 წამი"
```

### Prices and phone numbers

```swift
import KartuliFormat

KartuliMoney(1234, 50, .lari).formatted()                // "1 234.50 ₾"
KartuliPhoneNumber("555-12-34-56")?.formatted()          // "+995 555 12 34 56"
```

### Grammar

```swift
import KartuliGrammar

KartuliNoun("ფაილი").form(.inside)                       // "ფაილში"
5.kartuliCounted(KartuliNoun("ფაილი"), .inside)          // "5 ფაილში"
"iPhone".kartuliAttached(.on)                            // "iPhone-ზე"
```

### Checking translations: kartuli-lint

```sh
swift run kartuli-lint Resources/ --builtin-glossary
```

```
Resources/ka.lproj/Localizable.strings:1: warning: [glossary] „დასეივება“ → „შენახვა“ (key: save)
Resources/ka.lproj/Localizable.strings:2: error: [placeholders] placeholders differ: source %d, Georgian %@ (key: count)
```

Only placeholder mistakes are errors (they can crash the app); everything else is a warning.
Configure rules, brand names and your glossary (JSON or YAML) in `.kartuli-lint.json`.

In your build: add the plugin to a target, or in Xcode to *Build Phases → Run Build Tool Plug-ins*.
Warnings show in Xcode next to the file; placeholder errors fail the build.

```swift
.target(name: "MyApp", plugins: [.plugin(name: "KartuliLintPlugin", package: "KartuliKit")])
```

By hand: `swift package kartuli-lint` (checks the whole package).
See [docs/API-v0.2-Lint.md](docs/API-v0.2-Lint.md).

### Scripts

```swift
import KartuliCore

"Hello გამარჯობა".kartuliScripts                         // [.latin, .mkhedruli]
"თბილისი და ქუთaისი".kartuliMixedScriptWords                    // ["ქუთaისი"]  (Latin "a")
"ᲗᲑᲘᲚᲘᲡᲘ".kartuliNormalized()                            // "თბილისი"
```

## Demo app

[Examples/KartuliKitDemo](Examples/KartuliKitDemo) is a small SwiftUI app for iPhone, iPad and Mac with one
screen per module: type something and see every result live. Open
`Examples/KartuliKitDemo/KartuliKitDemo.xcodeproj` in Xcode 16 or later and press ⌘R.

## Roadmap

- **v0.1** - Core, Casing, Translit, Numbers
- **v0.2** - Search, Typography, `kartuli-lint` CLI
- **v0.3** - Dates, Format, lint build plugin
- **v0.4** - Grammar
- **v1.0** - Stable API, full DocC, KartuliUI; language rules, data and test cases in shared JSON
- **TypeScript** - npm package `kartulikit` in [`js/`](js) (all modules except the linter and SwiftUI; not published yet), built from the same JSON
- **Kotlin** - Android/JVM library `com.lashasoft:kartulikit` in [`kotlin/`](kotlin) (all modules except the linter and SwiftUI; not published yet), built from the same JSON

The v0.1 API design is in [docs/API-v0.1.md](docs/API-v0.1.md); status and next steps in [docs/HANDOFF.md](docs/HANDOFF.md).

## Contributing

Issues and pull requests are welcome. Language rules are reviewed by a native speaker before
they are merged: please include real examples and, if possible, a source. See
[CONTRIBUTING.md](CONTRIBUTING.md).

## License

Apache License 2.0. See [LICENSE](LICENSE).

Made by Lasha Gogsadze ([LashaSoft](https://github.com/lasha3901)), author of Tvali.

---

## ქართულად

**KartuliKit** - ღია კოდის Swift პაკეტი ქართული ენის მხარდაჭერისთვის Apple-ის და სერვერული
Swift-ის დეველოპერებისთვის. ის ერთ ადგილას აგროვებს იმ კოდს, რომელსაც ყოველ ქართულ აპში
თავიდან ვწერთ: დამწერლობის ამოცნობა, uppercase მთავრულის გარეშე, ოფიციალური რომანიზაცია,
კლავიატურის განლაგების გასწორება, რიცხვები სიტყვებით, თარიღები, გრამატიკა და linter
ლოკალიზაციის ფაილებისთვის.

> **ექსპერიმენტული:** 1.0-მდე API შეიძლება შეიცვალოს.

### რატომ

- `"შენახვა".uppercased()` აბრუნებს `"ᲨᲔᲜᲐᲮᲕᲐ"`-ს (მთავრული). მთავრული მთლიან სიტყვას ან ფრაზას გამოკვეთს.
  `kartuliUppercased(georgian: .preserve)` მხედრულს უცვლელად ტოვებს იქ, სადაც შრიფტს მთავრული არ აქვს
  ან სისტემა წარწერას თავად ადიდებს.
- რომანიზაცია ეროვნული სისტემით (2002): `"თბილისი".kartuliRomanized()` → `"tbilisi"`.
- ინგლისურ განლაგებაზე აკრეფილი ქართული: `"gamarjoba"` → `"გამარჯობა"`.

### პრინციპები

- Swift 6, არცერთი გარე dependency, iOS / macOS / Linux
- თითოეული მოდული ცალკე target-ია
- ყველა ენობრივ წესს აქვს ტესტი რეალური ქართული მაგალითებით
- ენობრივ წესებს ქართულენოვანი ავტორი ამოწმებს; წესები არ „იგონება“
- კოდის კომენტარები ორ ენაზეა: ინგლისურად და ქართულად

### ინსტალაცია

Swift Package Manager: `https://github.com/lasha3901/KartuliKit.git`, ვერსია `0.3.0`-დან.
შემდეგ დაამატე საჭირო მოდული, მაგალითად `KartuliCasing`.

### დემო აპი

[Examples/KartuliKitDemo](Examples/KartuliKitDemo) - პატარა SwiftUI აპი iPhone-ის, iPad-ის და Mac-ისთვის,
თითო ეკრანი თითო მოდულზე: აკრიფე ტექსტი და შედეგს მაშინვე ნახავ. გახსენი
`Examples/KartuliKitDemo/KartuliKitDemo.xcodeproj` Xcode 16-ში (ან უფრო ახალში) და დააჭირე ⌘R.

### გეგმა

- **v0.1** - Core, Casing, Translit, Numbers
- **v0.2** - Search, Typography, `kartuli-lint` CLI
- **v0.3** - Dates, Format, lint build plugin
- **v0.4** - Grammar
- **v1.0** - სტაბილური API, DocC, KartuliUI; ენის წესები, მონაცემები და ტესტები საერთო JSON-ში
- **TypeScript** - npm პაკეტი `kartulikit` [`js/`](js)-ში (ყველა მოდული, გარდა linter-ისა და SwiftUI-სი; ჯერ გამოუქვეყნებელი), იმავე JSON-იდან
- **Kotlin** - Android/JVM ბიბლიოთეკა `com.lashasoft:kartulikit` [`kotlin/`](kotlin)-ში (ყველა მოდული, გარდა linter-ისა და SwiftUI-სი; ჯერ გამოუქვეყნებელი), იმავე JSON-იდან

### წვლილის შეტანა

Issue-ები და pull request-ები მისასალმებელია. ენობრივი წესის დამატებისას მიუთითე რეალური
მაგალითები და, თუ შესაძლებელია, წყარო.

### ლიცენზია

Apache-2.0. ავტორი: ლაშა გოგსაძე (LashaSoft).
