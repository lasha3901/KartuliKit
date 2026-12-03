# KartuliKit

**An open-source Georgian language toolkit for Swift, TypeScript/JavaScript and Kotlin.**

**ქართული ენის ღია კოდის ბიბლიოთეკა Swift-ის, TypeScript/JavaScript-ისა და Kotlin-ისთვის.**

[English](#english) · [ქართული](#ქართულად)

---

## English

[ქართული დოკუმენტაცია ↓](#ქართულად)

**Contents:**
[Introduction](#introduction) ·
[Why KartuliKit?](#why-kartulikit) ·
[Stability](#stability) ·
[Supported platforms](#supported-platforms) ·
[Installation](#installation) ·
[Modules](#modules) ·
[Consistent API naming](#consistent-api-naming) ·
[Quick start](#quick-start-swift) ·
[Demo application](#demo-application) ·
[Interactive web demo](#interactive-web-demo) ·
[Repository layout](#repository-layout) ·
[Updating language rules](#updating-language-rules) ·
[Roadmap](#roadmap) ·
[Project principles](#project-principles) ·
[Contributing](#contributing) ·
[License](#license) ·
[Dictionary data sources](#dictionary-data-sources) ·
[Author](#author)

### Introduction

An open-source Georgian language toolkit for Swift, TypeScript/JavaScript and Kotlin.

KartuliKit provides script detection and conversion, letter case handling with control over Mtavruli, Latin
transliteration, keyboard layout correction, numbers in words, date and time formatting, prices and phone numbers,
Georgian grammar, search, typography and tools for checking translations.

[Official website](https://kartulikit.lashasoft.com) · [Interactive demo](https://kartulikit.lashasoft.com/demo/)

### Why KartuliKit?

Georgian language support often requires developers to implement the same language-specific functionality
repeatedly across different applications and websites.

KartuliKit brings these capabilities together in a reusable, open-source toolkit, allowing developers to focus on
their products instead of repeatedly implementing Georgian language rules.

### Stability

> [!NOTE]
> Stable. KartuliKit 1.0.0 is released for Swift, TypeScript/JavaScript and Kotlin. The public API follows
> semantic versioning: breaking API changes are made only in a new major version (2.0). The optional dictionary
> packages are versioned separately (see [Modules](#modules)).

### Supported platforms

**One set of language rules, three libraries.**

Language rules, data tables and test cases are maintained in shared JSON files in the [`rules/`](rules) directory.
Each library is generated from the same data tables and must pass the same test cases.

| Platform | Package | Supported platforms | Source directory | Documentation |
|---|---|---|---|---|
| Swift | SwiftPM `KartuliKit` | iOS 15+, macOS 12+, Linux | [`swift/`](swift) | DocC in each module |
| TypeScript / JavaScript | npm [`kartulikit`](https://www.npmjs.com/package/kartulikit) | Browsers, Node.js 18+ | [`js/`](js) | [js/README.md](js/README.md) |
| Kotlin | Maven Central [`com.lashasoft:kartulikit`](https://central.sonatype.com/artifact/com.lashasoft/kartulikit) | Android (minSdk 21), JVM (Java 8+) | [`kotlin/`](kotlin) | [kotlin/README.md](kotlin/README.md) |

All three libraries share the same principles: no third-party dependencies, a modular architecture that allows
you to import only what you need, and the Apache-2.0 license.

### Installation

#### Swift

Add KartuliKit as a dependency in your `Package.swift` file, then include only the modules required by your target.

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/lasha3901/KartuliKit.git", from: "1.0.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "KartuliCasing", package: "KartuliKit"),
        .product(name: "KartuliTranslit", package: "KartuliKit"),
    ]),
]
```

In Xcode, select *File → Add Package Dependencies…* and enter the repository URL:
`https://github.com/lasha3901/KartuliKit.git`

Then select the modules you need.

#### TypeScript / JavaScript

Install the KartuliKit package using npm:

```sh
npm install kartulikit
```

Import the functionality you need from the corresponding module. For example, to use Latin transliteration:

```ts
import { kartuliRomanized } from "kartulikit/translit";
```

#### Kotlin

KartuliKit is available through Maven Central for Android and JVM projects. Add the package to your Gradle
dependencies:

```kotlin
dependencies {
    implementation("com.lashasoft:kartulikit:1.0.0")
}
```

For platform-specific usage instructions and API examples, see the corresponding documentation: DocC in each
Swift module, [js/README.md](js/README.md) and [kotlin/README.md](kotlin/README.md).

### Modules

| Module | Functionality | Swift | TypeScript / JS | Kotlin |
|---|---|:-:|:-:|:-:|
| Core | Script detection and conversion (Mkhedruli, Mtavruli, Asomtavruli, Nuskhuri, Latin and Cyrillic), mixed-script word detection and normalization. | ✓ | ✓ | ✓ |
| Casing | Uppercase conversion with control over Mtavruli. | ✓ | ✓ | ✓ |
| Translit | Latin transliteration (2002 national standard) and correction of text typed using the wrong keyboard layout. | ✓ | ✓ | ✓ |
| Numbers | Numbers in words using the Georgian vigesimal system, ordinal numbers, monetary amounts and Georgian alphabetic numerals. | ✓ | ✓ | ✓ |
| Dates | Grammatical forms of month and weekday names, date formatting („2026 წლის 30 ნოემბერი“), relative time expressions and durations. | ✓ | ✓ | ✓ |
| Format | Formatting prices („1 234.50 ₾“) and Georgian phone numbers („+995 555 12 34 56“). | ✓ | ✓ | ✓ |
| Grammar | Noun declension (ფაილში, მანქანის), postpositions, adjective and noun agreement, number and noun combinations, and attaching Georgian postpositions to foreign words (iPhone-ზე). | ✓ | ✓ | ✓ |
| Search | Search across Georgian and Latin scripts (`tbilisi` = `თბილისი`), keyboard layout correction, prefix matching, typo tolerance and recognition of different word forms. | ✓ | ✓ | ✓ |
| Typography | Georgian quotation marks („…“) and word count. | ✓ | ✓ | ✓ |
| SwiftUI | SwiftUI utilities for Georgian text and letter case handling: `KartuliText` and `.kartuliUppercasing(_:)`. | ✓ | | |
| Lint | Translation checking of `.xcstrings` and `.strings` files with the `kartuli-lint` command-line tool and Xcode / SwiftPM plugins. | ✓ | | |
| Dictionary (optional) | Optional dictionary-based conversion of Georgian text typed in Latin letters, using a word list of approximately 200,000 entries: `kudi` → ქუდი, `gamarjoba` → გამარჯობა. | ✓* | ✓* | ✓* |

\* Dictionary is versioned separately from the 1.0.0 libraries:
- TypeScript / JavaScript: the separate npm package `kartulikit-dictionary` (0.1.0, [`js/dictionary`](js/dictionary)):
  `npm install kartulikit-dictionary`.
- Swift: the `KartuliDictionary` product is on the `main` branch and will ship in the next Swift release; it is not
  part of the 1.0.0 tag.
- Kotlin: the separate artifact `com.lashasoft:kartulikit-dictionary` ([`kotlin/dictionary`](kotlin/dictionary)) is
  implemented but not yet published on Maven Central.

Each platform follows a consistent module naming convention:
- Swift modules: `KartuliCore`, `KartuliCasing`, etc.
- npm subpaths: `kartulikit/core`, `kartulikit/casing`, etc.
- Kotlin packages: `com.lashasoft.kartulikit.core`, `com.lashasoft.kartulikit.casing`, etc.

### Consistent API naming

KartuliKit follows the same API naming conventions across all three platforms while respecting the conventions of
each programming language.

Swift properties and methods on `String` or `Int` correspond to functions in TypeScript and extensions in Kotlin.
TypeScript uses the value as the first argument. Swift argument labels correspond to options objects in TypeScript
and named parameters in Kotlin.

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

### Quick start (Swift)

The following examples demonstrate the main features of KartuliKit using Swift. Equivalent TypeScript and Kotlin
examples are available in [js/README.md](js/README.md) and [kotlin/README.md](kotlin/README.md).

#### Letter case and Mtavruli

Since Unicode 11, uppercase conversion of Mkhedruli produces Mtavruli characters: `"შენახვა".uppercased()` returns
`"ᲨᲔᲜᲐᲮᲕᲐ"`. Georgian uses Mtavruli to emphasize entire words or phrases rather than individual initial letters.

KartuliKit converts Georgian text to Mtavruli by default when uppercasing. Use the `.preserve` mode to retain
Mkhedruli, particularly when a font does not support Mtavruli or when the user interface automatically converts
labels to uppercase.

```swift
import KartuliCasing

"Save შენახვა".kartuliUppercased()                       // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
"Save შენახვა".kartuliUppercased(georgian: .preserve)    // "SAVE შენახვა"

// SwiftUI: keep Mkhedruli where the system uppercases labels (List section headers, buttons)
KartuliText("შენახვა Save")
    .textCase(.uppercase)
    .kartuliUppercasing(.preserve)                      // "შენახვა SAVE"
```

#### Latin transliteration (2002 national standard)

Convert Georgian text to Latin characters using the national transliteration standard. The library supports
transliteration both with and without apostrophes.

```swift
import KartuliTranslit

"თბილისი".kartuliRomanized()                                    // "tbilisi"
"წყალტუბო".kartuliRomanized()                                   // "tsqaltubo"
"წყალტუბო".kartuliRomanized(.nationalWithApostrophes)           // "ts'q'alt'ubo"
```

#### Keyboard layout correction

Correct text entered using the wrong keyboard layout. Conversion is supported in both directions between Georgian
and Latin keyboard layouts.

```swift
"gamarjoba".kartuliKeyboardLayoutFixed(.latinToGeorgian)  // "გამარჯობა"
"ჰელლო".kartuliKeyboardLayoutFixed(.georgianToLatin)      // "hello"
```

#### Numbers

Convert numbers into Georgian words, generate ordinal numbers in full and abbreviated forms, express monetary
amounts in words, and represent numbers using Georgian alphabetic numerals.

```swift
import KartuliNumbers

21.kartuliWords                                          // "ოცდაერთი"
1985.kartuliWords                                        // "ათას ცხრაას ოთხმოცდახუთი"
21.kartuliOrdinalWords                                   // "ოცდამეერთე"
21.kartuliOrdinalShort                                   // "21-ე"
KartuliMoney(5, 30, .lari).words()                       // "ხუთი ლარი და ოცდაათი თეთრი"
2026.kartuliAlphabeticNumeral()                         // "ცკვ"
```

#### Dates and time

Format dates and times in Georgian, use the appropriate grammatical forms of month names, express relative time
and format durations.

```swift
import KartuliDates

KartuliMonth.november.name(.genitive)                    // "ნოემბრის"
date.kartuliFormatted(includesTime: true)                // "2026 წლის 30 ნოემბერი, 14:30"
date.kartuliRelative(to: now)                            // "5 წუთის წინ"
kartuliDuration(seconds: 3930)                           // "1 საათი, 5 წუთი და 30 წამი"
```

#### Prices and phone numbers

Format monetary amounts and Georgian phone numbers using consistent formatting conventions.

```swift
import KartuliFormat

KartuliMoney(1234, 50, .lari).formatted()                // "1 234.50 ₾"
KartuliPhoneNumber("555-12-34-56")?.formatted()          // "+995 555 12 34 56"
```

#### Georgian grammar

Generate noun forms, apply Georgian postpositions, combine numbers with nouns and attach Georgian postpositions
to foreign words.

```swift
import KartuliGrammar

KartuliNoun("ფაილი").form(.inside)                       // "ფაილში"
5.kartuliCounted(KartuliNoun("ფაილი"), .inside)          // "5 ფაილში"
"iPhone".kartuliAttached(.on)                            // "iPhone-ზე"
```

#### Script detection and normalization

Identify the scripts used in a text, detect words containing characters from different scripts and normalize
Georgian text.

```swift
import KartuliCore

"Hello გამარჯობა".kartuliScripts                         // [.latin, .mkhedruli]
"თბილისი და ქუთaისი".kartuliMixedScriptWords                    // ["ქუთaისი"]  (Latin "a")
"ᲗᲑᲘᲚᲘᲡᲘ".kartuliNormalized()                            // "თბილისი"
```

#### Search

Find Georgian text however the query is typed: Georgian or Latin letters, the Georgian keyboard layout, the start
of a word, a typo or another form of the word. The best matches come first.

```swift
import KartuliSearch

"ბაღდათი".kartuliMatches("baghdati")   // true - Latin letters
"ბაღდათი".kartuliMatches("baRdaTi")    // true - keyboard layout
"ბაღდათი".kartuliMatches("ბაღდ")       // true - prefix
"ბაღდათი".kartuliMatches("bagdadi")    // true - one typo
"ბაღდათი".kartuliMatches("ბაღდათში")   // true - another form

let places = ["ბაღდათი", "ბაგრატის ტაძარი", "გელათის მონასტერი", "წყალტუბო"]
places.kartuliSearch("bagrat") { $0 }   // ["ბაგრატის ტაძარი", "ბაღდათი"] - best first
places.kartuliSearch("wyaltubo") { $0 } // ["წყალტუბო"]
```

#### Typography

Replace `"…"`, `“…”` and `«…»` around Georgian text with Georgian quotation marks „…“, and count words.

```swift
import KartuliTypography

"ფილმი \"ჯარისკაცის მამა\"".kartuliTypographyFixed()  // "ფილმი „ჯარისკაცის მამა“"
"«ბაგრატის ტაძარი»".kartuliTypographyFixed()          // "„ბაგრატის ტაძარი“"
"ღილაკი \"Save\"".kartuliTypographyFixed()           // "ღილაკი \"Save\"" - no Georgian inside
"ბაგრატის ტაძარი აშენდა 1003 წელს".kartuliWordCount  // 5
```

#### Dictionary: Latin → Georgian (optional)

Convert Georgian text typed in Latin letters into Georgian script with a word list. Status per platform:
see [Modules](#modules).

```swift
import KartuliDictionary

"gamarjoba, rogor xar?".kartuliFromInformalLatin()  // "გამარჯობა, როგორ ხარ?"
"tbilisshi".kartuliFromInformalLatin()              // "თბილისში"
"axali iPhone".kartuliFromInformalLatin()           // "ახალი iPhone"
"kudi".kartuliInformalCandidates()                  // ["ქუდი", "კუდი"]
```

#### Translation checking: kartuli-lint (Swift only)

The `kartuli-lint` tool checks localization files (`.xcstrings` and `.strings`) for translation issues and
inconsistencies. Incorrect format placeholders are reported as errors because they may cause the application to
crash. Other detected issues are reported as warnings.

Configure the validation rules, brand names and your glossary (JSON or YAML) in `.kartuli-lint.json`.

```sh
swift run kartuli-lint Resources/ --builtin-glossary
```

```
Resources/ka.lproj/Localizable.strings:1: warning: [glossary] „დასეივება“ → „შენახვა“ (key: save)
Resources/ka.lproj/Localizable.strings:2: error: [placeholders] placeholders differ: source %d, Georgian %@ (key: count)
```

Add the plugin to your Swift package target or configure it in Xcode under *Build Phases → Run Build Tool
Plug-ins*. Warnings appear alongside the corresponding files in Xcode. Placeholder errors prevent the build from
completing successfully.

```swift
.target(name: "MyApp", plugins: [.plugin(name: "KartuliLintPlugin", package: "KartuliKit")])
```

To run it by hand on the whole package: `swift package kartuli-lint`.
See [docs/API-v0.2-Lint.md](docs/API-v0.2-Lint.md).

### Demo application

The KartuliKitDemo SwiftUI application demonstrates the library's functionality on iPhone, iPad and Mac. Each
module has a dedicated screen where you can enter data and immediately see the results.

Open [`swift/Examples/KartuliKitDemo/KartuliKitDemo.xcodeproj`](swift/Examples/KartuliKitDemo) in Xcode 16 or
later and press ⌘R to run the application.

### Interactive web demo

Explore KartuliKit's browser-supported functionality without installing the library. The interactive web demo
uses the JavaScript version of KartuliKit.

[Try the interactive demo](https://kartulikit.lashasoft.com/demo/)

### Repository layout

```text
Package.swift  Swift package manifest
               Required at the repository root by SwiftPM.
               Package targets reference files in swift/.

rules/         Shared language rules
               data/ - language data tables (JSON)
               tests/ - shared test cases (JSON)

swift/         Swift implementation
               Sources/ - source code
               Tests/ - tests
               Plugins/ - kartuli-lint plugins
               Examples/ - demo application
               Tools/RulesGenerator - rules generator

js/            TypeScript / JavaScript implementation
               npm package: kartulikit
               dictionary/ - npm package: kartulikit-dictionary

kotlin/        Kotlin implementation
               Android and JVM
               dictionary/ - Maven artifact: kartulikit-dictionary

docs/          API design documentation and decisions
```

### Updating language rules

Shared JSON files in the [`rules/`](rules) directory are the single source of truth for language rules and data
tables.

To modify a language rule, update the corresponding JSON files and regenerate the implementations for Swift,
TypeScript and Kotlin:

```sh
swift run --package-path swift/Tools/RulesGenerator rules-generator   # Swift
cd js && npm run generate                                             # TypeScript
cd kotlin && ./gradlew generateRules                                  # Kotlin
```

For detailed instructions, see [rules/README.md](rules/README.md) and [CONTRIBUTING.md](CONTRIBUTING.md).

After updating the language rules, run the tests for all three platforms to verify that their behavior remains
consistent. New language rules must be accompanied by appropriate test cases.

```sh
swift test                  # Swift
cd js && npm test           # TypeScript
cd kotlin && ./gradlew check  # Kotlin
```

### Roadmap

Statuses: **Released** - available in a published version; **Implemented** - built, but possibly not yet
published; **In development** - work in progress; **Planned** - planned for the future.

| Version | Contents | Status |
|---|---|---|
| v0.1 | Core, Casing, Translit and Numbers modules | Released (0.1.0) |
| v0.2 | Search, Typography and the `kartuli-lint` command-line tool | Released (0.2.0) |
| v0.3 | Dates, Format and build-time translation checking | Released (0.3.0) |
| v0.4 | Grammar, adjective agreement and word-form search | Released (part of 1.0.0) |
| v1.0 | Stable public API, complete DocC documentation, and shared JSON files for language rules, data tables and test cases | Released (1.0.0) |
| TypeScript / JavaScript | Published on npm as `kartulikit`. Supports the shared language modules for browsers and Node.js. | Released (1.0.0) |
| Kotlin | Published on Maven Central as `com.lashasoft:kartulikit`. Supports the shared language modules for Android and JVM. | Released (1.0.0) |
| KartuliDictionary | An optional dictionary-based module for converting Georgian text typed in Latin letters into Georgian script, using word frequency data to resolve ambiguous spellings. | npm: Released (0.1.0); Swift and Kotlin: Implemented |
| KartuliUI | User interface utilities for Georgian language support, including font fallback, line height adjustment and language switching. | Planned |

API design documentation and architectural decisions are available in [`docs/`](docs). The current development
status and next steps are documented in [docs/HANDOFF.md](docs/HANDOFF.md).

### Project principles

- No third-party dependencies.
- Modular architecture that allows developers to import only the functionality they need.
- Shared test cases based on authentic Georgian language examples.
- Language rules are verified by native Georgian speakers rather than invented.
- Code comments and documentation are written in both English and Georgian.

### Contributing

Contributions to KartuliKit are welcome, including bug reports, suggestions, language rule corrections and pull
requests.

All new or modified language rules must be reviewed by a native Georgian speaker before being merged. Please
provide authentic Georgian language examples and, whenever possible, a reference source.

Language rules must be updated in the shared JSON files in the [`rules/`](rules) directory rather than separately
in each platform implementation.

For detailed contribution guidelines, see [CONTRIBUTING.md](CONTRIBUTING.md).

**You don't have to be a developer to contribute.**

Georgian language specialists, teachers, translators and native speakers can help improve KartuliKit by
identifying linguistic inaccuracies, providing examples, suggesting corrections and reviewing language rules.

### License

KartuliKit is distributed under the Apache License 2.0. See the [LICENSE](LICENSE) file for the full license terms.

### Dictionary data sources

The optional `KartuliDictionary` module uses language data derived from the following sources:

| Source | License |
|---|---|
| Georgian Spell Checking Dictionary (Hunspell ka, ka_GE.spell) by Gabriel Margiani, [github.com/gamag/ka_GE.spell](https://github.com/gamag/ka_GE.spell), as packaged in the npm package dictionary-ka by Titus Wormer | MIT |
| ↳ built from GeoWordsDatabase by Dato Bumbeishvili, [github.com/bumbeishvili/GeoWordsDatabase](https://github.com/bumbeishvili/GeoWordsDatabase) | MIT |
| ↳ built from An Crúbadán Georgian word list by Kevin Scannell, [crubadan.org/languages/ka](http://crubadan.org/languages/ka) | CC BY 4.0 |
| Frequency_Dictionary_GE_363_202 by Irakli (irakli97), [github.com/irakli97/Frequency_Dictionary_GE_363_202](https://github.com/irakli97/Frequency_Dictionary_GE_363_202) | MIT |

For detailed information about data sources, attribution and third-party license terms, see the [NOTICE](NOTICE)
file.

### Author

Created and maintained by Lasha Gogsadze, founder of LashaSoft and creator of Tvali.

| | Link |
|---|---|
| Personal website | https://lashagogsadze.com |
| LashaSoft | https://lashasoft.com |
| GitHub | https://github.com/lasha3901 |
| Tvali | https://github.com/lasha3901/tvali |

---

## ქართულად

[English documentation ↑](#english)

**სარჩევი:**
[შესავალი](#შესავალი) ·
[რატომ KartuliKit?](#რატომ-kartulikit) ·
[სტაბილურობა](#სტაბილურობა) ·
[მხარდაჭერილი პლატფორმები](#მხარდაჭერილი-პლატფორმები) ·
[ინსტალაცია](#ინსტალაცია) ·
[მოდულები](#მოდულები) ·
[API-ის ერთიანი სახელდება](#api-ის-ერთიანი-სახელდება) ·
[გამოყენების მაგალითები](#გამოყენების-მაგალითები-swift) ·
[დემო აპლიკაცია](#დემო-აპლიკაცია) ·
[ინტერაქტიული ვებდემო](#ინტერაქტიული-ვებდემო) ·
[რეპოზიტორის სტრუქტურა](#რეპოზიტორის-სტრუქტურა) ·
[ენობრივი წესების განახლება](#ენობრივი-წესების-განახლება) ·
[განვითარების გეგმა](#განვითარების-გეგმა) ·
[პროექტის პრინციპები](#პროექტის-პრინციპები) ·
[წვლილის შეტანა](#წვლილის-შეტანა) ·
[ლიცენზია](#ლიცენზია) ·
[ლექსიკონის მონაცემების წყაროები](#ლექსიკონის-მონაცემების-წყაროები) ·
[ავტორი](#ავტორი)

### შესავალი

ქართული ენის ღია კოდის ბიბლიოთეკა Swift-ის, TypeScript/JavaScript-ისა და Kotlin-ისთვის.

KartuliKit უზრუნველყოფს დამწერლობების ამოცნობასა და გარდაქმნას, ასოთა რეგისტრის მართვას მთავრულის გამოყენების
კონტროლით, ლათინურ ტრანსლიტერაციას, კლავიატურის არასწორი განლაგებით აკრეფილი ტექსტის გასწორებას, რიცხვების
სიტყვიერად გამოსახვას, თარიღისა და დროის, ფასებისა და ტელეფონის ნომრების ფორმატირებას, ქართული გრამატიკული
წესების გამოყენებას, ძიებას, ტიპოგრაფიასა და თარგმანების შემოწმებას.

[ოფიციალური ვებგვერდი](https://kartulikit.lashasoft.com) · [ინტერაქტიული დემო](https://kartulikit.lashasoft.com/demo/)

### რატომ KartuliKit?

ქართული ენის მხარდაჭერისას დეველოპერებს ხშირად უწევთ ერთი და იმავე ენობრივი ფუნქციების თავიდან შექმნა
სხვადასხვა აპლიკაციისა და ვებგვერდისთვის.

KartuliKit ამ შესაძლებლობებს მრავალჯერადი გამოყენებისთვის განკუთვნილ ღია კოდის ბიბლიოთეკაში აერთიანებს.
დეველოპერებს შეუძლიათ ყურადღება საკუთარ პროდუქტებზე გაამახვილონ, ქართული ენობრივი წესების ყოველი ახალი
პროექტისთვის თავიდან დანერგვის ნაცვლად.

### სტაბილურობა

> [!NOTE]
> სტაბილური ვერსია. KartuliKit-ის 1.0.0 ვერსია Swift-ის, TypeScript/JavaScript-ისა და Kotlin-ისთვის
> გამოქვეყნებულია. საჯარო API სემანტიკურ ვერსიონირებას მიჰყვება: წინა ვერსიებთან თავსებადობის დამრღვევი
> ცვლილებები მხოლოდ ახალ ძირითად ვერსიაში (2.0) შეიძლება გამოჩნდეს. დამატებითი ლექსიკონის პაკეტებს საკუთარი
> ვერსიები აქვს (იხ. [მოდულები](#მოდულები)).

### მხარდაჭერილი პლატფორმები

**ერთიანი ენობრივი წესები, სამი ბიბლიოთეკა.**

ენობრივი წესები, მონაცემთა ცხრილები და სატესტო მაგალითები [`rules/`](rules) საქაღალდეში, საერთო JSON ფაილებში
ინახება. თითოეული ბიბლიოთეკა მონაცემთა ერთი და იმავე ცხრილების საფუძველზე იქმნება და ერთსა და იმავე სატესტო
მაგალითებს უნდა აკმაყოფილებდეს.

| პლატფორმა | პაკეტი | მხარდაჭერილი პლატფორმები | საწყისი კოდის საქაღალდე | დოკუმენტაცია |
|---|---|---|---|---|
| Swift | SwiftPM `KartuliKit` | iOS 15+, macOS 12+, Linux | [`swift/`](swift) | DocC თითოეულ მოდულში |
| TypeScript / JavaScript | npm [`kartulikit`](https://www.npmjs.com/package/kartulikit) | ბრაუზერები, Node.js 18+ | [`js/`](js) | [js/README.md](js/README.md) |
| Kotlin | Maven Central [`com.lashasoft:kartulikit`](https://central.sonatype.com/artifact/com.lashasoft/kartulikit) | Android (minSdk 21), JVM (Java 8+) | [`kotlin/`](kotlin) | [kotlin/README.md](kotlin/README.md) |

სამივე ბიბლიოთეკა საერთო პრინციპებს ეფუძნება: მესამე მხარის ბიბლიოთეკების გარეშე მუშაობა, მოდულური აგებულება,
რომელიც მხოლოდ საჭირო მოდულების დამატების საშუალებას იძლევა, და Apache-2.0 ლიცენზია.

### ინსტალაცია

#### Swift-ისთვის

დაამატე KartuliKit პაკეტი `Package.swift` ფაილში, შემდეგ კი მიუთითე მხოლოდ ის მოდულები, რომლებიც შესაბამის
სამიზნეს (target) სჭირდება.

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/lasha3901/KartuliKit.git", from: "1.0.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "KartuliCasing", package: "KartuliKit"),
        .product(name: "KartuliTranslit", package: "KartuliKit"),
    ]),
]
```

Xcode-ში აირჩიე *File → Add Package Dependencies…* და მიუთითე რეპოზიტორის მისამართი:
`https://github.com/lasha3901/KartuliKit.git`

შემდეგ აირჩიე საჭირო მოდულები.

#### TypeScript / JavaScript-ისთვის

დააინსტალირე KartuliKit პაკეტი npm-ის საშუალებით:

```sh
npm install kartulikit
```

შესაბამისი მოდულიდან შემოიტანე მხოლოდ საჭირო ფუნქციები. მაგალითად, ლათინური ტრანსლიტერაციის გამოსაყენებლად:

```ts
import { kartuliRomanized } from "kartulikit/translit";
```

#### Kotlin-ისთვის

KartuliKit ხელმისაწვდომია Maven Central-ის საშუალებით Android-ისა და JVM-ის პროექტებისთვის. დაამატე პაკეტი
Gradle-ის დამოკიდებულებების ჩამონათვალში:

```kotlin
dependencies {
    implementation("com.lashasoft:kartulikit:1.0.0")
}
```

თითოეული პლატფორმისთვის განკუთვნილი გამოყენების ინსტრუქციები და API-ის მაგალითები იხილე შესაბამის
დოკუმენტაციაში: DocC Swift-ის თითოეულ მოდულში, [js/README.md](js/README.md) და [kotlin/README.md](kotlin/README.md).

### მოდულები

| მოდული | ფუნქციონალი | Swift | TypeScript / JS | Kotlin |
|---|---|:-:|:-:|:-:|
| Core | დამწერლობების ამოცნობა და გარდაქმნა (მხედრული, მთავრული, ასომთავრული, ნუსხური, ლათინური და კირილიცა), სხვადასხვა დამწერლობით შედგენილი სიტყვების გამოვლენა და ნორმალიზაცია. | ✓ | ✓ | ✓ |
| Casing | ასოების ზედა რეგისტრში გადაყვანა მთავრულის გამოყენების კონტროლით. | ✓ | ✓ | ✓ |
| Translit | ლათინური ტრანსლიტერაცია (2002 წლის ეროვნული სტანდარტი) და კლავიატურის არასწორი განლაგებით აკრეფილი ტექსტის გასწორება. | ✓ | ✓ | ✓ |
| Numbers | რიცხვების სიტყვიერად გამოსახვა ქართული ოცობითი სისტემის მიხედვით, რიგობითი რიცხვები, ფულადი თანხები და რიცხვების ქართული ასოებით გამოსახვა. | ✓ | ✓ | ✓ |
| Dates | თვეებისა და კვირის დღეების სახელწოდებების გრამატიკული ფორმები, თარიღების ფორმატირება („2026 წლის 30 ნოემბერი“), დროის ფარდობითი გამოსახვა და ხანგრძლივობა. | ✓ | ✓ | ✓ |
| Format | ფასებისა („1 234.50 ₾“) და ქართული ტელეფონის ნომრების („+995 555 12 34 56“) ფორმატირება. | ✓ | ✓ | ✓ |
| Grammar | არსებითი სახელების ბრუნება (ფაილში, მანქანის), თანდებულების გამოყენება, ზედსართავი და არსებითი სახელების შეწყობა, რიცხვითი და არსებითი სახელების შეწყობა და უცხო სიტყვებზე ქართული თანდებულების დართვა (iPhone-ზე). | ✓ | ✓ | ✓ |
| Search | ძიება ქართული და ლათინური ასოებით (`tbilisi` = `თბილისი`), კლავიატურის განლაგების გათვალისწინებით, სიტყვის საწყისი ნაწილითა და აკრეფის შეცდომების მიუხედავად, ასევე სიტყვის სხვადასხვა ფორმის ამოცნობა. | ✓ | ✓ | ✓ |
| Typography | ქართული ბრჭყალების („…“) გამოყენება და სიტყვების დათვლა. | ✓ | ✓ | ✓ |
| SwiftUI | SwiftUI-ის დამხმარე საშუალებები ქართული ტექსტისა და ასოთა რეგისტრის სამართავად: `KartuliText` და `.kartuliUppercasing(_:)`. | ✓ | | |
| Lint | `.xcstrings` და `.strings` ფაილებში თარგმანების შემოწმება ბრძანების სტრიქონიდან `kartuli-lint` ხელსაწყოს საშუალებით და Xcode-ისა და SwiftPM-ის გაფართოებებით. | ✓ | | |
| Dictionary (დამატებითი) | დამატებითი ლექსიკონის მოდული ლათინური ასოებით აკრეფილი ქართული ტექსტის ქართულ დამწერლობაზე გადასაყვანად, დაახლოებით 200 000 სიტყვისგან შემდგარი ლექსიკონის გამოყენებით: `kudi` → ქუდი, `gamarjoba` → გამარჯობა. | ✓* | ✓* | ✓* |

\* ლექსიკონის მოდულს 1.0.0 ბიბლიოთეკებისგან დამოუკიდებელი ვერსიები აქვს:
- TypeScript / JavaScript: ცალკე npm პაკეტი `kartulikit-dictionary` (0.1.0, [`js/dictionary`](js/dictionary)):
  `npm install kartulikit-dictionary`.
- Swift: `KartuliDictionary` პროდუქტი `main` შტოშია და Swift-ის მომდევნო ვერსიაში გამოქვეყნდება; 1.0.0 ვერსიაში
  ის არ შედის.
- Kotlin: ცალკე პაკეტი `com.lashasoft:kartulikit-dictionary` ([`kotlin/dictionary`](kotlin/dictionary)) შექმნილია,
  თუმცა Maven Central-ზე ჯერ არ გამოქვეყნებულა.

თითოეულ პლატფორმაზე მოდულების სახელდება ერთიან წესს ემყარება:
- Swift-ის მოდულები: `KartuliCore`, `KartuliCasing` და სხვ.
- npm-ის მოდულების მისამართები: `kartulikit/core`, `kartulikit/casing` და სხვ.
- Kotlin-ის პაკეტები: `com.lashasoft.kartulikit.core`, `com.lashasoft.kartulikit.casing` და სხვ.

### API-ის ერთიანი სახელდება

KartuliKit სამივე პლატფორმაზე API-ის სახელდების ერთიან წესებს იყენებს და ამავდროულად ითვალისწინებს თითოეული
პროგრამირების ენის თავისებურებებს.

Swift-ში `String` ან `Int` ტიპის თვისებებსა და მეთოდებს TypeScript-ში ფუნქციები, ხოლო Kotlin-ში გაფართოებები
შეესაბამება. TypeScript-ში მნიშვნელობა ფუნქციას პირველ არგუმენტად გადაეცემა. Swift-ის არგუმენტების სახელებს
TypeScript-ში პარამეტრების ობიექტები, ხოლო Kotlin-ში სახელდებული პარამეტრები შეესაბამება.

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

### გამოყენების მაგალითები (Swift)

ქვემოთ მოცემული მაგალითები Swift-ის გამოყენებით წარმოაჩენს KartuliKit-ის ძირითად შესაძლებლობებს. შესაბამისი
მაგალითები TypeScript-ისა და Kotlin-ისთვის ხელმისაწვდომია [js/README.md](js/README.md) და
[kotlin/README.md](kotlin/README.md) ფაილებში.

#### ასოთა რეგისტრი და მთავრული

Unicode-ის მე-11 ვერსიიდან მხედრული ასოების ზედა რეგისტრში გადაყვანისას მიიღება მთავრული ასოები:
`"შენახვა".uppercased()` აბრუნებს `"ᲨᲔᲜᲐᲮᲕᲐ"`-ს. ქართულში მთავრული გამოიყენება მთლიანი სიტყვების ან ფრაზების
გამოსაკვეთად და არა მხოლოდ საწყისი ასოს გასადიდებლად.

ზედა რეგისტრში გარდაქმნისას KartuliKit ნაგულისხმევად იყენებს მთავრულს. მხედრული დამწერლობის შესანარჩუნებლად
გამოიყენე `.preserve` რეჟიმი, განსაკუთრებით მაშინ, როდესაც შრიფტს მთავრული ასოების მხარდაჭერა არ აქვს ან
მომხმარებლის ინტერფეისი წარწერებს ავტომატურად გადაიყვანს ზედა რეგისტრში.

```swift
import KartuliCasing

"Save შენახვა".kartuliUppercased()                       // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
"Save შენახვა".kartuliUppercased(georgian: .preserve)    // "SAVE შენახვა"

// SwiftUI: მხედრული დატოვე იქ, სადაც სისტემა წარწერებს ზედა რეგისტრში გადაიყვანს (List-ის სექციების სათაურები, ღილაკები)
KartuliText("შენახვა Save")
    .textCase(.uppercase)
    .kartuliUppercasing(.preserve)                      // "შენახვა SAVE"
```

#### ლათინური ტრანსლიტერაცია (2002 წლის ეროვნული სტანდარტი)

ქართული ტექსტის ლათინური ასოებით გამოსახვა ეროვნული ტრანსლიტერაციის სტანდარტის მიხედვით. ბიბლიოთეკა მხარს
უჭერს ტრანსლიტერაციას როგორც აპოსტროფების გამოყენებით, ისე მათ გარეშე.

```swift
import KartuliTranslit

"თბილისი".kartuliRomanized()                                    // "tbilisi"
"წყალტუბო".kartuliRomanized()                                   // "tsqaltubo"
"წყალტუბო".kartuliRomanized(.nationalWithApostrophes)           // "ts'q'alt'ubo"
```

#### კლავიატურის არასწორი განლაგებით აკრეფილი ტექსტის გასწორება

კლავიატურის არასწორი განლაგებით აკრეფილი ტექსტის გასწორება. მხარდაჭერილია გარდაქმნა ორივე მიმართულებით,
ქართულ და ლათინურ განლაგებებს შორის.

```swift
"gamarjoba".kartuliKeyboardLayoutFixed(.latinToGeorgian)  // "გამარჯობა"
"ჰელლო".kartuliKeyboardLayoutFixed(.georgianToLatin)      // "hello"
```

#### რიცხვები

რიცხვების ქართულად სიტყვიერად გამოსახვა, რიგობითი რიცხვების სრული და შემოკლებული ფორმების შექმნა, ფულადი
თანხების სიტყვიერად გადმოცემა და რიცხვების ქართული ასოებით გამოსახვა.

```swift
import KartuliNumbers

21.kartuliWords                                          // "ოცდაერთი"
1985.kartuliWords                                        // "ათას ცხრაას ოთხმოცდახუთი"
21.kartuliOrdinalWords                                   // "ოცდამეერთე"
21.kartuliOrdinalShort                                   // "21-ე"
KartuliMoney(5, 30, .lari).words()                       // "ხუთი ლარი და ოცდაათი თეთრი"
2026.kartuliAlphabeticNumeral()                         // "ცკვ"
```

#### თარიღი და დრო

თარიღისა და დროის ქართულად ფორმატირება, თვეების სახელწოდებების შესაბამისი გრამატიკული ფორმების გამოყენება,
დროის ფარდობითი გამოსახვა და ხანგრძლივობის ფორმატირება.

```swift
import KartuliDates

KartuliMonth.november.name(.genitive)                    // "ნოემბრის"
date.kartuliFormatted(includesTime: true)                // "2026 წლის 30 ნოემბერი, 14:30"
date.kartuliRelative(to: now)                            // "5 წუთის წინ"
kartuliDuration(seconds: 3930)                           // "1 საათი, 5 წუთი და 30 წამი"
```

#### ფასები და ტელეფონის ნომრები

ფულადი თანხებისა და ქართული ტელეფონის ნომრების ფორმატირება ერთიანი წესების მიხედვით.

```swift
import KartuliFormat

KartuliMoney(1234, 50, .lari).formatted()                // "1 234.50 ₾"
KartuliPhoneNumber("555-12-34-56")?.formatted()          // "+995 555 12 34 56"
```

#### ქართული გრამატიკა

არსებითი სახელების სხვადასხვა ფორმის შექმნა, ქართული თანდებულების გამოყენება, რიცხვითი და არსებითი სახელების
შეწყობა და უცხო სიტყვებზე ქართული თანდებულების დართვა.

```swift
import KartuliGrammar

KartuliNoun("ფაილი").form(.inside)                       // "ფაილში"
5.kartuliCounted(KartuliNoun("ფაილი"), .inside)          // "5 ფაილში"
"iPhone".kartuliAttached(.on)                            // "iPhone-ზე"
```

#### დამწერლობების ამოცნობა და ნორმალიზაცია

ტექსტში გამოყენებული დამწერლობების ამოცნობა, სხვადასხვა დამწერლობის ასოების შემცველი სიტყვების გამოვლენა და
ქართული ტექსტის ნორმალიზაცია.

```swift
import KartuliCore

"Hello გამარჯობა".kartuliScripts                         // [.latin, .mkhedruli]
"თბილისი და ქუთaისი".kartuliMixedScriptWords                    // ["ქუთaისი"]  (ლათინური "a")
"ᲗᲑᲘᲚᲘᲡᲘ".kartuliNormalized()                            // "თბილისი"
```

#### ძიება

ქართული ტექსტის პოვნა, როგორც არ უნდა აიკრიფოს მოთხოვნა: ქართული ან ლათინური ასოებით, ქართული განლაგებით,
სიტყვის საწყისი ნაწილით, შეცდომით ან სიტყვის სხვა ფორმით. საუკეთესო შედეგები პირველია.

```swift
import KartuliSearch

"ბაღდათი".kartuliMatches("baghdati")   // true - ლათინური ასოები
"ბაღდათი".kartuliMatches("baRdaTi")    // true - კლავიატურის განლაგება
"ბაღდათი".kartuliMatches("ბაღდ")       // true - სიტყვის საწყისი ნაწილი
"ბაღდათი".kartuliMatches("bagdadi")    // true - ერთი შეცდომა
"ბაღდათი".kartuliMatches("ბაღდათში")   // true - სხვა ფორმა

let places = ["ბაღდათი", "ბაგრატის ტაძარი", "გელათის მონასტერი", "წყალტუბო"]
places.kartuliSearch("bagrat") { $0 }   // ["ბაგრატის ტაძარი", "ბაღდათი"] - საუკეთესო პირველია
places.kartuliSearch("wyaltubo") { $0 } // ["წყალტუბო"]
```

#### ტიპოგრაფია

ქართული ტექსტის გარშემო `"…"`, `“…”` და `«…»` ბრჭყალების ქართული ბრჭყალებით („…“) ჩანაცვლება და სიტყვების დათვლა.

```swift
import KartuliTypography

"ფილმი \"ჯარისკაცის მამა\"".kartuliTypographyFixed()  // "ფილმი „ჯარისკაცის მამა“"
"«ბაგრატის ტაძარი»".kartuliTypographyFixed()          // "„ბაგრატის ტაძარი“"
"ღილაკი \"Save\"".kartuliTypographyFixed()           // "ღილაკი \"Save\"" - შიგნით ქართული არ არის
"ბაგრატის ტაძარი აშენდა 1003 წელს".kartuliWordCount  // 5
```

#### ლექსიკონი: ლათინურიდან ქართულად (დამატებითი)

ლათინური ასოებით აკრეფილი ქართული ტექსტის ქართულ დამწერლობაზე გადაყვანა სიტყვების სიით. სტატუსი
პლატფორმების მიხედვით იხილე [მოდულებში](#მოდულები).

```swift
import KartuliDictionary

"gamarjoba, rogor xar?".kartuliFromInformalLatin()  // "გამარჯობა, როგორ ხარ?"
"tbilisshi".kartuliFromInformalLatin()              // "თბილისში"
"axali iPhone".kartuliFromInformalLatin()           // "ახალი iPhone"
"kudi".kartuliInformalCandidates()                  // ["ქუდი", "კუდი"]
```

#### თარგმანების შემოწმება: kartuli-lint (მხოლოდ Swift-ისთვის)

`kartuli-lint` ხელსაწყო ლოკალიზაციის ფაილებში (`.xcstrings` და `.strings`) თარგმანის ხარვეზებსა და
შეუსაბამობებს ამოწმებს. ფორმატირების ჩანაცვლების ნიშნების (placeholders) არასწორი გამოყენება შეცდომად
აღინიშნება, რადგან შესაძლოა აპლიკაციის ავარიული დასრულება გამოიწვიოს. სხვა გამოვლენილი ხარვეზები გაფრთხილების
სახით არის წარმოდგენილი.

შემოწმების წესები, ბრენდების სახელწოდებები და საკუთარი ტერმინების ლექსიკონი (JSON ან YAML) განსაზღვრე
`.kartuli-lint.json` ფაილში.

```sh
swift run kartuli-lint Resources/ --builtin-glossary
```

```
Resources/ka.lproj/Localizable.strings:1: warning: [glossary] „დასეივება“ → „შენახვა“ (key: save)
Resources/ka.lproj/Localizable.strings:2: error: [placeholders] placeholders differ: source %d, Georgian %@ (key: count)
```

დაამატე გაფართოება Swift პაკეტის შესაბამის სამიზნეს (target) ან გამართე იგი Xcode-ში, განყოფილებაში
*Build Phases → Run Build Tool Plug-ins*. გაფრთხილებები Xcode-ში შესაბამის ფაილებთან გამოჩნდება. ჩანაცვლების
ნიშნებთან დაკავშირებული შეცდომების არსებობისას პროექტის აწყობა ვერ დასრულდება წარმატებით.

```swift
.target(name: "MyApp", plugins: [.plugin(name: "KartuliLintPlugin", package: "KartuliKit")])
```

მთელი პაკეტის ხელით შესამოწმებლად: `swift package kartuli-lint`.
იხილე [docs/API-v0.2-Lint.md](docs/API-v0.2-Lint.md).

### დემო აპლიკაცია

KartuliKitDemo არის SwiftUI-ზე შექმნილი აპლიკაცია, რომელიც ბიბლიოთეკის შესაძლებლობებს iPhone-ზე, iPad-სა და
Mac-ზე წარმოაჩენს. თითოეულ მოდულს საკუთარი ეკრანი აქვს, სადაც შეგიძლია შეიყვანო მონაცემები და შედეგები
დაუყოვნებლივ იხილო.

გახსენი [`swift/Examples/KartuliKitDemo/KartuliKitDemo.xcodeproj`](swift/Examples/KartuliKitDemo) Xcode-ის მე-16
ან უფრო ახალ ვერსიაში და აპლიკაციის გასაშვებად დააჭირე ⌘R-ს.

### ინტერაქტიული ვებდემო

გამოცადე KartuliKit-ის ბრაუზერში ხელმისაწვდომი შესაძლებლობები ბიბლიოთეკის დაყენების გარეშე. ინტერაქტიული
ვებდემო KartuliKit-ის JavaScript ვერსიას იყენებს.

[სცადე ინტერაქტიული დემო](https://kartulikit.lashasoft.com/demo/)

### რეპოზიტორის სტრუქტურა

```text
Package.swift  Swift პაკეტის აღწერის ფაილი
               SwiftPM მოითხოვს მის განთავსებას
               რეპოზიტორის ძირითად საქაღალდეში.
               პაკეტის სამიზნეები იყენებს swift/
               საქაღალდეში განთავსებულ ფაილებს.

rules/         საერთო ენობრივი წესები
               data/ - ენობრივი მონაცემების ცხრილები (JSON)
               tests/ - საერთო სატესტო მაგალითები (JSON)

swift/         Swift-ის ვერსია
               Sources/ - საწყისი კოდი
               Tests/ - ტესტები
               Plugins/ - kartuli-lint-ის გაფართოებები
               Examples/ - დემო აპლიკაცია
               Tools/RulesGenerator - წესების გენერატორი

js/            TypeScript / JavaScript-ის ვერსია
               npm პაკეტი: kartulikit
               dictionary/ - npm პაკეტი: kartulikit-dictionary

kotlin/        Kotlin-ის ვერსია
               Android და JVM
               dictionary/ - Maven პაკეტი: kartulikit-dictionary

docs/          API-ის დაპროექტების დოკუმენტაცია
               და მიღებული გადაწყვეტილებები
```

### ენობრივი წესების განახლება

[`rules/`](rules) საქაღალდეში განთავსებული საერთო JSON ფაილები ენობრივი წესებისა და მონაცემთა ცხრილების ერთიანი
წყაროა.

ენობრივი წესის შესაცვლელად განაახლე შესაბამისი JSON ფაილები და მათ საფუძველზე ხელახლა შექმენი Swift-ის,
TypeScript-ისა და Kotlin-ის შესაბამისი ვერსიები:

```sh
swift run --package-path swift/Tools/RulesGenerator rules-generator   # Swift
cd js && npm run generate                                             # TypeScript
cd kotlin && ./gradlew generateRules                                  # Kotlin
```

დეტალური ინსტრუქციები იხილე [rules/README.md](rules/README.md) და [CONTRIBUTING.md](CONTRIBUTING.md) ფაილებში.

ენობრივი წესების განახლების შემდეგ გაუშვი სამივე პლატფორმის ტესტები, რათა დარწმუნდე, რომ ბიბლიოთეკების მუშაობა
კვლავ ერთმანეთთან შესაბამისობაშია. ახალი ენობრივი წესის დამატებას უნდა ახლდეს შესაბამისი სატესტო მაგალითები.

```sh
swift test                  # Swift
cd js && npm test           # TypeScript
cd kotlin && ./gradlew check  # Kotlin
```

### განვითარების გეგმა

სტატუსები: **გამოქვეყნებულია** - ფუნქციონალი ხელმისაწვდომია გამოქვეყნებულ ვერსიაში; **განხორციელებულია** -
ფუნქციონალი შექმნილია, თუმცა შესაძლოა ჯერ არ იყოს გამოქვეყნებული; **შემუშავების პროცესშია** - ფუნქციონალზე
მიმდინარეობს მუშაობა; **დაგეგმილია** - სამომავლოდ განსახორციელებელი ფუნქციონალი.

| ვერსია | შინაარსი | სტატუსი |
|---|---|---|
| v0.1 | Core, Casing, Translit და Numbers მოდულები | გამოქვეყნებულია (0.1.0) |
| v0.2 | Search, Typography და ბრძანების სტრიქონიდან გამოსაყენებელი `kartuli-lint` ხელსაწყო | გამოქვეყნებულია (0.2.0) |
| v0.3 | Dates, Format და თარგმანების შემოწმება პროექტის აწყობისას | გამოქვეყნებულია (0.3.0) |
| v0.4 | Grammar, ზედსართავი და არსებითი სახელების შეწყობა, სიტყვის სხვადასხვა ფორმით ძიება | გამოქვეყნებულია (1.0.0-ის ნაწილი) |
| v1.0 | სტაბილური საჯარო API, სრულყოფილი DocC დოკუმენტაცია და საერთო JSON ფაილები ენობრივი წესების, მონაცემთა ცხრილებისა და სატესტო მაგალითებისთვის | გამოქვეყნებულია (1.0.0) |
| TypeScript / JavaScript | გამოქვეყნებულია npm-ზე `kartulikit` სახელით. საერთო ენობრივი მოდულების მხარდაჭერა ბრაუზერებისა და Node.js-ისთვის. | გამოქვეყნებულია (1.0.0) |
| Kotlin | გამოქვეყნებულია Maven Central-ზე `com.lashasoft:kartulikit` სახელით. საერთო ენობრივი მოდულების მხარდაჭერა Android-ისა და JVM-ისთვის. | გამოქვეყნებულია (1.0.0) |
| KartuliDictionary | დამატებითი ლექსიკონის მოდული ლათინური ასოებით აკრეფილი ქართული ტექსტის ქართულ დამწერლობაზე გადასაყვანად. რამდენიმე შესაძლო ვარიანტიდან შესაბამისი სიტყვის შესარჩევად გამოიყენება სიტყვების გამოყენების სიხშირის მონაცემები. | npm: გამოქვეყნებულია (0.1.0); Swift და Kotlin: განხორციელებულია |
| KartuliUI | მომხმარებლის ინტერფეისში ქართული ენის მხარდამჭერი დამხმარე საშუალებები, მათ შორის ალტერნატიული შრიფტის ავტომატური შერჩევა, სტრიქონის სიმაღლის მართვა და ენის გადართვა. | დაგეგმილია |

API-ის დაპროექტების დოკუმენტაცია და არქიტექტურული გადაწყვეტილებები განთავსებულია [`docs/`](docs) საქაღალდეში.
განვითარების მიმდინარე მდგომარეობა და მომდევნო ნაბიჯები აღწერილია [docs/HANDOFF.md](docs/HANDOFF.md) ფაილში.

### პროექტის პრინციპები

- მესამე მხარის ბიბლიოთეკების გარეშე მუშაობა.
- მოდულური აგებულება, რომელიც დეველოპერს მხოლოდ საჭირო ფუნქციების გამოყენების საშუალებას აძლევს.
- ქართული ენის რეალურ მაგალითებზე დაფუძნებული საერთო სატესტო მონაცემები.
- ენობრივ წესებს ამოწმებენ ადამიანები, რომელთა მშობლიური ენაც ქართულია. წესები თვითნებურად არ იქმნება.
- პროგრამული კოდის კომენტარები და დოკუმენტაცია ინგლისურ და ქართულ ენებზეა დაწერილი.

### წვლილის შეტანა

პროექტში წვლილის შეტანა მისასალმებელია, მათ შორის ხარვეზების შესახებ შეტყობინებები, შემოთავაზებები, ენობრივი
წესების შესწორებები და კოდის ცვლილების მოთხოვნები (Pull Request).

ახალი ან შეცვლილი ენობრივი წესი პროექტში შეტანამდე უნდა გადაამოწმოს ადამიანმა, რომლის მშობლიური ენაც ქართულია.
ცვლილებას უნდა ახლდეს ქართული ენის რეალური მაგალითები და, შესაძლებლობის შემთხვევაში, შესაბამისი წყარო.

ენობრივი წესები უნდა განახლდეს [`rules/`](rules) საქაღალდეში განთავსებულ საერთო JSON ფაილებში და არა თითოეული
პლატფორმის კოდში დამოუკიდებლად.

პროექტში წვლილის შეტანის დეტალური ინსტრუქციები იხილე [CONTRIBUTING.md](CONTRIBUTING.md) ფაილში.

**პროექტში წვლილის შესატანად პროგრამირების ცოდნა აუცილებელი არ არის.**

ქართული ენის სპეციალისტებს, მასწავლებლებს, მთარგმნელებსა და ადამიანებს, რომელთა მშობლიური ენაც ქართულია,
შეუძლიათ KartuliKit-ის გაუმჯობესებაში მონაწილეობა მიიღონ ენობრივი უზუსტობების გამოვლენით, მაგალითების
მოწოდებით, შესწორებების შეთავაზებითა და ენობრივი წესების გადამოწმებით.

### ლიცენზია

KartuliKit ვრცელდება Apache License 2.0 ლიცენზიის პირობებით. ლიცენზიის სრული პირობები იხილე [LICENSE](LICENSE)
ფაილში.

### ლექსიკონის მონაცემების წყაროები

დამატებითი `KartuliDictionary` მოდული იყენებს შემდეგ წყაროებზე დაფუძნებულ ენობრივ მონაცემებს:

| წყარო | ლიცენზია |
|---|---|
| Georgian Spell Checking Dictionary (Hunspell ka, ka_GE.spell), ავტორი Gabriel Margiani, [github.com/gamag/ka_GE.spell](https://github.com/gamag/ka_GE.spell), Titus Wormer-ის npm პაკეტ dictionary-ka-ში შეფუთული სახით | MIT |
| ↳ შექმნილია GeoWordsDatabase-ის საფუძველზე, ავტორი Dato Bumbeishvili, [github.com/bumbeishvili/GeoWordsDatabase](https://github.com/bumbeishvili/GeoWordsDatabase) | MIT |
| ↳ შექმნილია An Crúbadán-ის ქართული სიტყვების სიის საფუძველზე, ავტორი Kevin Scannell, [crubadan.org/languages/ka](http://crubadan.org/languages/ka) | CC BY 4.0 |
| Frequency_Dictionary_GE_363_202, ავტორი Irakli (irakli97), [github.com/irakli97/Frequency_Dictionary_GE_363_202](https://github.com/irakli97/Frequency_Dictionary_GE_363_202) | MIT |

მონაცემების წყაროების, ავტორებისა და მესამე მხარის ლიცენზიების პირობების შესახებ დეტალური ინფორმაცია იხილე
[NOTICE](NOTICE) ფაილში.

### ავტორი

პროექტის ავტორი და დეველოპერია ლაშა გოგსაძე, LashaSoft-ის დამფუძნებელი და Tvali-ის შემქმნელი.

| | ბმული |
|---|---|
| პირადი ვებგვერდი | https://lashagogsadze.com |
| LashaSoft | https://lashasoft.com |
| GitHub | https://github.com/lasha3901 |
| Tvali | https://github.com/lasha3901/tvali |
