# KartuliKit

**Georgian language support for Swift, TypeScript/JavaScript and Kotlin.** Script detection, casing without
unwanted Mtavruli, official romanization, keyboard layout fixes, numbers in words, dates, prices and phone numbers,
noun cases, search, typography and a linter for your `.xcstrings`.

**ქართული ენის მხარდაჭერა Swift-ის, TypeScript/JavaScript-ის და Kotlin-ისთვის.** [ქართული სექცია ↓](#ქართულად)

> [!WARNING]
> **Experimental.** KartuliKit is below 1.0. The API can change in any minor release.
>
> **ექსპერიმენტული.** 1.0-მდე API შეიძლება შეიცვალოს ნებისმიერ minor ვერსიაში.

One set of language rules, three libraries. The rules, data tables and test cases live once, as JSON, in
[`rules/`](rules); every library is generated from the same tables and must pass the same test cases.

| | Swift | TypeScript / JavaScript | Kotlin |
|---|---|---|---|
| Package | SwiftPM `KartuliKit` | npm [`kartulikit`](https://www.npmjs.com/package/kartulikit) | Maven Central [`com.lashasoft:kartulikit`](https://central.sonatype.com/artifact/com.lashasoft/kartulikit) |
| Runs on | iOS 15+, macOS 12+, Linux | Browsers, Node.js 18+ | Android (minSdk 21), JVM (Java 8+) |
| Folder | [`swift/`](swift) | [`js/`](js) | [`kotlin/`](kotlin) |
| Docs | DocC in each module | [js/README.md](js/README.md) | [kotlin/README.md](kotlin/README.md) |

All three: **zero dependencies**, one module per area (import only what you need), Apache-2.0.

## Installation

### Swift (Swift Package Manager)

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

In Xcode: *File → Add Package Dependencies…* and paste `https://github.com/lasha3901/KartuliKit.git`.

### TypeScript / JavaScript (npm)

```sh
npm install kartulikit
```

```ts
import { kartuliRomanized } from "kartulikit/translit";
```

### Kotlin (Gradle, Android / JVM)

From Maven Central ([`kotlin/`](kotlin)):

```kotlin
dependencies {
    implementation("com.lashasoft:kartulikit:0.1.0")
}
```

## Modules

| Module | What it does | Swift | TS | Kotlin |
|---|---|:-:|:-:|:-:|
| Core | Script detection (Mkhedruli, Mtavruli, Asomtavruli, Nuskhuri, Latin, Cyrillic), mixed-script words, script conversion, normalization | ✓ | ✓ | ✓ |
| Casing | Uppercasing with control over Mtavruli | ✓ | ✓ | ✓ |
| Translit | National romanization (2002), wrong keyboard layout fix | ✓ | ✓ | ✓ |
| Numbers | Numbers in words (vigesimal), ordinals, money, alphabetic numerals | ✓ | ✓ | ✓ |
| Dates | Month and weekday forms, „2026 წლის 30 ნოემბერი“, relative time, durations | ✓ | ✓ | ✓ |
| Format | Prices „1 234.50 ₾“, phone numbers „+995 555 12 34 56“ | ✓ | ✓ | ✓ |
| Grammar | Noun cases and postpositions (ფაილში, მანქანის), adjectives, number + noun, iPhone-ზე | ✓ | ✓ | ✓ |
| Search | `tbilisi` = `თბილისი`, keyboard layout, prefix, typos, word forms | ✓ | ✓ | ✓ |
| Typography | „Quotes“, word count | ✓ | ✓ | ✓ |
| SwiftUI | `KartuliText`, `.kartuliUppercasing(_:)` | ✓ | | |
| Lint | `kartuli-lint` CLI and Xcode / SwiftPM plugins for `.xcstrings` / `.strings` | ✓ | | |
| Dictionary (after 1.0, optional) | Chat-style Latin → Georgian with a ~200k word list: `kudi` → ქუდი, `gamarjoba` → გამარჯობა | ✓ | | |

Swift modules are named `KartuliCore`, `KartuliCasing` ...; npm subpaths `kartulikit/core`, `kartulikit/casing` ...;
Kotlin packages `com.lashasoft.kartulikit.core`, `com.lashasoft.kartulikit.casing` ...

## Same names everywhere

A Swift member on `String` or `Int` becomes a function that takes the value first in TypeScript, and an extension
in Kotlin. Swift argument labels become an options object (TypeScript) or named parameters (Kotlin).

```swift
// Swift
"წყალტუბო".kartuliRomanized()                     // "tsqaltubo"
1985.kartuliWords                                // "ათას ცხრაას ოთხმოცდახუთი"
KartuliNoun("ფაილი").form(.inside)               // "ფაილში"
```

```ts
// TypeScript
kartuliRomanized("წყალტუბო");                     // "tsqaltubo"
kartuliWords(1985);                              // "ათას ცხრაას ოთხმოცდახუთი"
new KartuliNoun("ფაილი").form("inside");         // "ფაილში"
```

```kotlin
// Kotlin
"წყალტუბო".kartuliRomanized()                     // "tsqaltubo"
1985.kartuliWords                                // "ათას ცხრაას ოთხმოცდახუთი"
KartuliNoun("ფაილი").form(KartuliNounForm.INSIDE) // "ფაილში"
```

Try it in the browser: [kartulikit.lashasoft.com/demo](https://kartulikit.lashasoft.com/demo).

## Quick tour (Swift)

The TypeScript and Kotlin versions of every example are in [js/README.md](js/README.md) and
[kotlin/README.md](kotlin/README.md).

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

### Scripts

```swift
import KartuliCore

"Hello გამარჯობა".kartuliScripts                         // [.latin, .mkhedruli]
"თბილისი და ქუთaისი".kartuliMixedScriptWords                    // ["ქუთaისი"]  (Latin "a")
"ᲗᲑᲘᲚᲘᲡᲘ".kartuliNormalized()                            // "თბილისი"
```

### Checking translations: kartuli-lint (Swift only)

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

## Demo app

[swift/Examples/KartuliKitDemo](swift/Examples/KartuliKitDemo) is a small SwiftUI app for iPhone, iPad and Mac with one
screen per module: type something and see every result live. Open
`swift/Examples/KartuliKitDemo/KartuliKitDemo.xcodeproj` in Xcode 16 or later and press ⌘R.

## Repository layout

```
Package.swift Swift package manifest (SwiftPM needs it at the root; its targets point into swift/)
rules/        shared language rules: data/ tables and tests/ cases (JSON), see rules/README.md
swift/        Swift: Sources/, Tests/, Plugins/ (kartuli-lint), Examples/ (demo app), Tools/RulesGenerator
js/           TypeScript / JavaScript (npm kartulikit)
kotlin/       Kotlin (Android / JVM)
docs/         API design notes and decisions
```

To change a language rule, change the JSON in `rules/` and regenerate all three libraries; see
[rules/README.md](rules/README.md) and [CONTRIBUTING.md](CONTRIBUTING.md).

## Roadmap

- **v0.1** - Core, Casing, Translit, Numbers
- **v0.2** - Search, Typography, `kartuli-lint` CLI
- **v0.3** - Dates, Format, lint build plugin
- **v0.4** - Grammar, adjectives, search word forms
- **v1.0** - Stable API, full DocC; language rules, data and test cases in shared JSON
- **TypeScript** - npm `kartulikit` 0.1.0, all modules except the linter and SwiftUI
- **Kotlin** - Maven Central `com.lashasoft:kartulikit` 0.1.0, all modules except the linter and SwiftUI
- **Later** - KartuliUI (font fallback, line height, language switcher)

API design notes are in [docs/](docs); status and next steps in [docs/HANDOFF.md](docs/HANDOFF.md).

## Contributing

Issues and pull requests are welcome. Language rules are reviewed by a native speaker before
they are merged: please include real examples and, if possible, a source. See
[CONTRIBUTING.md](CONTRIBUTING.md).

## License

Apache License 2.0. See [LICENSE](LICENSE).

The optional `KartuliDictionary` word list is built from Hunspell ka (MIT; GeoWordsDatabase, MIT; Crúbadán
by Kevin Scannell, CC BY 4.0) and Irakli's Frequency_Dictionary_GE_363_202 (MIT). See [NOTICE](NOTICE).

Made by Lasha Gogsadze ([LashaSoft](https://github.com/lasha3901)), author of Tvali.

---

## ქართულად

**KartuliKit** - ღია კოდის ბიბლიოთეკა ქართული ენის მხარდაჭერისთვის სამ ენაზე: **Swift** (iOS, macOS, Linux),
**TypeScript/JavaScript** (ბრაუზერი, Node.js) და **Kotlin** (Android, JVM). ის ერთ ადგილას აგროვებს იმ კოდს,
რომელსაც ყოველ ქართულ აპსა თუ საიტზე თავიდან ვწერთ: დამწერლობის ამოცნობა, uppercase მთავრულის კონტროლით,
ოფიციალური რომანიზაცია, კლავიატურის განლაგების გასწორება, რიცხვები სიტყვებით, თარიღები, ფასები და ტელეფონის
ნომრები, ბრუნვები, ძებნა, ტიპოგრაფია და linter ლოკალიზაციის ფაილებისთვის.

> **ექსპერიმენტული:** 1.0-მდე API შეიძლება შეიცვალოს.

### ერთი წესები, სამი ბიბლიოთეკა

ენის წესები, ცხრილები და ტესტები ერთხელ წერია, JSON-ად, [`rules/`](rules) საქაღალდეში. სამივე ბიბლიოთეკა
იმავე ცხრილებიდან გენერირდება და იმავე ტესტებს გადის, ამიტომ `"წყალტუბო"` ყველგან `"tsqaltubo"` გახდება.

| | Swift | TypeScript / JavaScript | Kotlin |
|---|---|---|---|
| პაკეტი | SwiftPM `KartuliKit` | npm [`kartulikit`](https://www.npmjs.com/package/kartulikit) | Maven Central [`com.lashasoft:kartulikit`](https://central.sonatype.com/artifact/com.lashasoft/kartulikit) |
| სად მუშაობს | iOS 15+, macOS 12+, Linux | ბრაუზერი, Node.js 18+ | Android (minSdk 21), JVM (Java 8+) |
| საქაღალდე | [`swift/`](swift) | [`js/`](js) | [`kotlin/`](kotlin) |

linter (`kartuli-lint`) და SwiftUI-ს დამხმარეები მხოლოდ Swift-შია.

### ინსტალაცია

- **Swift:** Swift Package Manager, `https://github.com/lasha3901/KartuliKit.git`, ვერსია `0.3.0`-დან.
  შემდეგ დაამატე საჭირო მოდული, მაგალითად `KartuliCasing`.
- **TypeScript / JavaScript:** `npm install kartulikit`, შემდეგ `import { kartuliRomanized } from "kartulikit/translit"`.
- **Kotlin (Android / JVM):** Maven Central-იდან, Gradle-ში:
  `implementation("com.lashasoft:kartulikit:0.1.0")`.

### სახელები ყველგან ერთნაირია

```swift
"წყალტუბო".kartuliRomanized()          // Swift, Kotlin: "tsqaltubo"
```

```ts
kartuliRomanized("წყალტუბო");          // TypeScript: "tsqaltubo"
```

ბრაუზერში სცადე: [kartulikit.lashasoft.com/demo](https://kartulikit.lashasoft.com/demo).

### რატომ

- `"შენახვა".uppercased()` აბრუნებს `"ᲨᲔᲜᲐᲮᲕᲐ"`-ს (მთავრული). მთავრული მთლიან სიტყვას ან ფრაზას გამოკვეთს.
  `kartuliUppercased(georgian: .preserve)` მხედრულს უცვლელად ტოვებს იქ, სადაც შრიფტს მთავრული არ აქვს
  ან სისტემა წარწერას თავად ადიდებს.
- რომანიზაცია ეროვნული სისტემით (2002): `"თბილისი".kartuliRomanized()` → `"tbilisi"`.
- ინგლისურ განლაგებაზე აკრეფილი ქართული: `"gamarjoba"` → `"გამარჯობა"`.
- რიცხვები და ბრუნვები: `1985` → „ათას ცხრაას ოთხმოცდახუთი“, „ფაილი“ → „ფაილში“.

### პრინციპები

- არცერთი გარე dependency, თითოეული მოდული ცალკეა
- ყველა ენობრივ წესს აქვს ტესტი რეალური ქართული მაგალითებით, საერთო სამივე ენისთვის
- ენობრივ წესებს ქართულენოვანი ავტორი ამოწმებს; წესები არ „იგონება“
- კოდის კომენტარები ორ ენაზეა: ინგლისურად და ქართულად

### დემო აპი

[swift/Examples/KartuliKitDemo](swift/Examples/KartuliKitDemo) - პატარა SwiftUI აპი iPhone-ის, iPad-ის და Mac-ისთვის,
თითო ეკრანი თითო მოდულზე: აკრიფე ტექსტი და შედეგს მაშინვე ნახავ. გახსენი
`swift/Examples/KartuliKitDemo/KartuliKitDemo.xcodeproj` Xcode 16-ში (ან უფრო ახალში) და დააჭირე ⌘R.

### გეგმა

- **v0.1** - Core, Casing, Translit, Numbers
- **v0.2** - Search, Typography, `kartuli-lint` CLI
- **v0.3** - Dates, Format, lint build plugin
- **v0.4** - Grammar, ზედსართავები, ძებნა სიტყვის ფორმებით
- **v1.0** - სტაბილური API, DocC; ენის წესები, მონაცემები და ტესტები საერთო JSON-ში
- **TypeScript** - npm `kartulikit` 0.1.0, ყველა მოდული, გარდა linter-ისა და SwiftUI-სი
- **Kotlin** - Maven Central `com.lashasoft:kartulikit` 0.1.0, ყველა მოდული, გარდა linter-ისა და SwiftUI-სი
- **მოგვიანებით** - KartuliUI (შრიფტები, სტრიქონის სიმაღლე, ენის გადამრთველი)

### წვლილის შეტანა

Issue-ები და pull request-ები მისასალმებელია. ენობრივი წესის დამატებისას მიუთითე რეალური
მაგალითები და, თუ შესაძლებელია, წყარო. ენის წესი იცვლება მხოლოდ `rules/`-ის JSON-ში.

### ლიცენზია

Apache-2.0. ავტორი: ლაშა გოგსაძე (LashaSoft).

არასავალდებულო `KartuliDictionary`-ის სიტყვების სია აწყობილია Hunspell ka-სა (MIT; GeoWordsDatabase, MIT;
Crúbadán, Kevin Scannell, CC BY 4.0) და ირაკლის Frequency_Dictionary_GE_363_202-იდან (MIT). იხ. [NOTICE](NOTICE).
