# Changelog

## 1.1.0 (Swift) and kartulikit-dictionary 0.2.0 (npm, Kotlin) / 1.1.0 და ლექსიკონი 0.2.0

New optional module: Latin → Georgian with a word list. No change to the existing modules or their API.
ახალი, არასავალდებულო მოდული: ლათინურიდან ქართულად სიტყვების სიით. არსებული მოდულები და მათი API არ შეცვლილა.

- Swift: the `KartuliDictionary` product (`.package(url: "https://github.com/lasha3901/KartuliKit.git", from: "1.1.0")`).
- npm: `kartulikit-dictionary` 0.2.0 (0.1.0 did not have the Shift letters below). / 0.1.0-ში Shift-ის ასოები არ იყო.
- Kotlin: `com.lashasoft:kartulikit-dictionary:0.2.0`, first release on Maven Central (no 0.1.0, so the version matches npm). / პირველი გამოშვება, ვერსია npm-ს ემთხვევა.

### KartuliDictionary (new, optional) / ახალი, არასავალდებულო

- `kartuliFromInformalLatin(dictionary:)` and `kartuliInformalCandidates(limit:dictionary:)`: Latin → Georgian with a bundled list of ~200k word forms and frequencies (`kudi` → ქუდი, `gamarjoba, rogor xar?` → „გამარჯობა, როგორ ხარ?“). Rules D1-D5 (Lasha, 2026-12-01), see `docs/API-v1.1-Dictionary.md`. Data from Hunspell ka and Irakli's frequency list, credits in `NOTICE`. Also as the npm package `kartulikit-dictionary` (`js/dictionary`) and the Maven artifact `com.lashasoft:kartulikit-dictionary` (`kotlin/dictionary`). / ლათინურიდან ქართულად სიტყვების სიით.
- Shift letters inside a Latin word work like on the Georgian keyboard (`mSvenieri` → მშვენიერი, `ZaRli` → ძაღლი) when the word is in the list; `iTunes`, `iPhone` stay Latin (Lasha, 2026-12-01). / Shift-ის ასოები სიტყვის შიგნით ქართული განლაგებით იკითხება.

## npm and Kotlin 1.0.0 / npm და Kotlin 1.0.0

- npm `kartulikit` and Maven `com.lashasoft:kartulikit` move from 0.1.0 to 1.0.0, so all three platforms are 1.0 (Swift since tag 1.0.0). The code and API are the same as in 0.1.0; from now on there are no breaking API changes before 2.0. `kartulikit-dictionary` stays 0.1.0. / npm და Kotlin 1.0.0-ზე გადავიდა, კოდი და API 0.1.0-ის იგივეა; 2.0-მდე API აღარ შეიცვლება შეუთავსებლად.

## 1.0.0 - 2026-12-01

The planned 0.4.0 was not released on its own; 1.0.0 includes everything below.
დაგეგმილი 0.4.0 ცალკე არ გამოსულა; 1.0.0 ქვემოთ ჩამოთვლილ ყველაფერს შეიცავს.

### Repository layout / რეპოზიტორიის სტრუქტურა

- The Swift code moved into `swift/` (`swift/Sources`, `swift/Tests`, `swift/Plugins`, `swift/Examples`, `swift/Tools/RulesGenerator`), next to `js/` and `kotlin/`. `Package.swift` stays at the root, so installing with SwiftPM from `https://github.com/lasha3901/KartuliKit.git` and all product names are unchanged. / Swift-ის კოდი `swift/`-ში გადავიდა; `Package.swift` ისევ ძირშია, ინსტალაცია არ იცვლება.

### Kotlin port / Kotlin ვერსია

- `kotlin/`: the Android/JVM library `com.lashasoft:kartulikit` (0.1.0 on Maven Central since 2026-12-01; Java 8 bytecode, Android minSdk 21, Kotlin 1.9+, zero runtime dependencies besides the Kotlin standard library) with the packages `com.lashasoft.kartulikit.core`, `.casing`, `.translit`, `.numbers`, `.format`, `.dates` (`java.time`), `.typography`, `.grammar` and `.search` (every module except `KartuliLint` and the SwiftUI parts), built from the same `rules/data` and passing the same `rules/tests` cases. Names match the Swift API (`"თბილისი".kartuliRomanized()`, `21.kartuliWords`). Publishing: `.github/workflows/kotlin-publish.yml` (manual). / Android/JVM ბიბლიოთეკა, იგივე წესები და ტესტები.

### TypeScript port (start) / TypeScript ვერსია (დასაწყისი)

- `js/`: the npm package `kartulikit` (not published yet) with `kartulikit/core`, `kartulikit/casing`, `kartulikit/translit`, `kartulikit/numbers`, `kartulikit/format`, `kartulikit/dates`, `kartulikit/typography`, `kartulikit/grammar` and `kartulikit/search` (every module except `KartuliLint` and the SwiftUI parts), built from the same `rules/data` and passing the same `rules/tests` cases. Names match the Swift API. / npm პაკეტი `kartulikit` (ჯერ გამოუქვეყნებელი), იგივე წესები და ტესტები.

### Breaking: 1.0 API review / 1.0-ის API-ს გადახედვა

Names are now consistent before 1.0: public types start with `Kartuli`, members on Swift/Apple types start with `kartuli`.
სახელები 1.0-მდე ერთნაირდება: საჯარო ტიპები `Kartuli`-ით იწყება, Swift/Apple-ის ტიპების წევრები `kartuli`-ით.

| Before / ადრე | Now / ახლა |
|---|---|
| `Script`, `Money`, `Romanization`, `LayoutConversion`, `NormalizationOptions`, `AlphabeticNumeralScript`, `TypographyIssue`, `TypographyOptions` | the same with `Kartuli` in front (`KartuliScript`, `KartuliMoney`, ...) |
| `GeorgianUppercasing`, `.georgianUppercasing(_:)`, `\.georgianUppercasing` | `KartuliUppercasing`, `.kartuliUppercasing(_:)`, `\.kartuliUppercasing` |
| `Money.kartuliWords(...)`, `Money.kartuliFormatted(...)` | `KartuliMoney.words(...)`, `KartuliMoney.formatted(...)` |
| `romanized(_:)` | `kartuliRomanized(_:)` |
| `convertingKeyboardLayout(_:layout:)` | `kartuliKeyboardLayoutFixed(_:)` (`KeyboardLayout` is internal until a second layout exists) |
| `georgianAlphabeticNumeral(_:)` | `kartuliAlphabeticNumeral(_:)` |
| `mixedScriptWords` | `kartuliMixedScriptWords` |
| `mkhedruliToAsomtavruli()`, `mtavruliToMkhedruli()`, `mkhedruliToMtavruli()`, `toMkhedruli()` | `kartuliConverted(to:)` (also `.nuskhuri`) |
| `kartuliCounted(_:_:inWords: true)` | `kartuliCounted(_:_:numbers: .words)`; `KartuliNumberStyle` is in `KartuliNumbers` |
| `kartuliGrouped(1234)` | `1234.kartuliGrouped` |
| `kartuliLowercased()` | `lowercased()` (removed: it was the same) |

- Hidden: `NounStems`, `KartuliNoun.formEndings` (and the other stem tables), `Unicode.Scalar.mkhedruliEquivalent` (and the other `*Equivalent`), `StringCatalogReader`, `StringsFileReader`, `Placeholder`.
- Fixed: `Money(-5, 30, .lari)` was -4.70, now -5.30; `minor` must be 0...99.

- `KartuliGrammar`: `KartuliNoun` with cases (nominative, ergative, dative, genitive, instrumental, adverbial) and postpositions (-ში, -ზე, -თან, -დან, -მდე, -თვის) for nouns ending in -ი, -ა, -ე, -ო, -უ; vowel-losing stems from a built-in list (months) or `syncopatedStem:`, never guessed; plural with -ები; `kartuliCounted` (5 ფაილში, ხუთ ფაილში); `kartuliAttached` for Latin words and numbers (iPhone-ზე, 5-ში).
- `KartuliSearch`: other forms of a noun match (`matchesWordForms`, on by default): „თბილისში“ finds „თბილისი“, „იანვარში“ finds „იანვრის“, „ფაილებში“ finds „ფაილი“, also from Latin queries (tbilisshi). Stems shorter than 3 letters are not used. `KartuliGrammar`: `kartuliNounStems`.
- Shared rules (start): `rules/` holds language-neutral JSON tables and test cases for the future TypeScript and Kotlin ports. Modules so far: `KartuliTranslit` (romanization table, keyboard layout), `KartuliNumbers` (number words, ordinals, money, alphabetic numerals), `KartuliDates` (month and weekday forms, dates, relative time, durations), `KartuliFormat` (prices, phone numbers), `KartuliGrammar` (noun forms, adjectives, stems; the forms now come from one table, `NounTables`, with the same output), `KartuliSearch` (query letters, scores), `KartuliTypography`, `KartuliCasing`, `KartuliCore`. The Swift tables are generated from the JSON (`Tools/RulesGenerator`), so rules change only in `rules/data`; CI checks the generated files are up to date. Swift tests read the cases and check that the Swift tables match the JSON. No change to the library API.
- Documentation: every module has a DocC landing page with an overview, real examples (ბაღდათი, 1984, ბაგრატის ტაძარი) and topics for all public API; every public symbol has a bilingual doc comment with parameters, return values and errors. No code changes.

## 0.3.0 - 2026-11-30

0.2.0 was not released on its own; 0.3.0 includes everything below.
0.2.0 ცალკე არ გამოსულა; 0.3.0 ქვემოთ ჩამოთვლილ ყველაფერს შეიცავს.


- `KartuliDates`: month forms (-ის, -ს, -ში, -მდე, -დან) and weekday forms (-ის, -ს, -ობით, -მდე, -დან), „2026 წლის 30 ნოემბერი“ (and „30 ნოემბერი, 2026“), 24-hour time „09:05“, relative time („5 წუთის წინ“, „გუშინ“, „2 წელიწადში“), durations („1 საათი, 5 წუთი და 30 წამი“, „1 სთ 5 წთ 30 წმ“). Works on Linux.
- `KartuliFormat`: prices „1 234.50 ₾“ (point before tetri, no-break space between thousands, sign after the number for ₾ $ €, whole amounts „5 ₾“), Georgian phone numbers (mobile „+995 555 12 34 56“, landline „+995 32 2 12 34 56“, local forms; accepts +995/00995, spaces, dashes, brackets; output never has dashes).
- `KartuliLintPlugin` (build plugin): runs `kartuli-lint` on a target's `.xcstrings` and `ka.lproj/*.strings` in SwiftPM and Xcode builds; warnings and errors show in Xcode, placeholder errors fail the build. Reads `.kartuli-lint.json` from the target folder or the package / project root.
- `KartuliLintCommand` (command plugin): `swift package kartuli-lint [options] [paths]`.
- `kartuli-lint --stamp <path>`: writes a file when there are no errors (used by the build plugin).

- `KartuliSearch`: search keys, Georgian keyboard layout and informal habits (x, g, dj, y, w), prefix and typo-tolerant matching, ranked `kartuliSearch`.
- `KartuliLint` and the `kartuli-lint` CLI: checks Georgian translations in `.xcstrings` and `<language>.lproj/*.strings` (glossary with stems like `ავარი*`, quotes, mixed scripts, untranslated strings, placeholders as errors, em dash opt-in). Glossary in JSON or YAML, `.kartuli-lint.json` configuration, small opt-in built-in glossary. Output in Xcode's format or JSON.
- `KartuliTypography`: Georgian quotes „…“ (fixes "…", “…”, «…» around Georgian text), word count, `TypographyIssue` for `kartuli-lint`.

## 0.1.0 - 2026-11-30

First experimental release. The API can change before 1.0.
პირველი ექსპერიმენტული ვერსია. 1.0-მდე API შეიძლება შეიცვალოს.

- `KartuliCore`: script detection, mixed-script words, Mtavruli/Khutsuri → Mkhedruli, normalization.
- `KartuliCasing`: `kartuliUppercased(georgian:)` (Mtavruli by default, `.preserve` keeps Mkhedruli), SwiftUI `KartuliText` and `.georgianUppercasing(_:)`.
- `KartuliTranslit`: National romanization (2002), without apostrophes by default (`.nationalWithApostrophes` adds them); Georgian QWERTY layout conversion (macOS and iOS). Archaic letters romanized by pronunciation (provisional), Khutsuri like Mkhedruli.
- `KartuliNumbers`: cardinal words (vigesimal, up to trillions), ordinals (words and short form), money (lari, dollar, euro; zero parts omitted by default), alphabetic numerals (Mkhedruli, Asomtavruli, 1...10 000).
- DocC catalogs for all modules.
- `KartuliCore`: `mkhedruliToAsomtavruli()`.
