# Shared rules / საერთო წესები

Language-neutral data tables and test cases for KartuliKit. The Swift package, and the planned TypeScript
(npm) and Kotlin ports, must all pass the same cases. Only rules confirmed by Lasha go here.

KartuliKit-ის ენაზე დამოუკიდებელი ცხრილები და ტესტები. Swift პაკეტმა და მომავალმა TypeScript (npm) და
Kotlin ვერსიებმა ერთი და იგივე ტესტები უნდა გაიარონ. აქ მხოლოდ ლაშას მიერ დადასტურებული წესები იწერება.

## Layout / სტრუქტურა

```
rules/
  data/<module>/<table>.json      tables (letters, words, forms) / ცხრილები (ასოები, სიტყვები, ფორმები)
  tests/<module>/<function>.json  test cases / ტესტები
```

`<module>` is the Swift module name without `Kartuli`, in lowercase: `translit`, `numbers`, `dates` ...
`<module>` არის Swift მოდულის სახელი `Kartuli`-ს გარეშე, პატარა ასოებით.

| File / ფაილი | Swift |
| --- | --- |
| `data/translit/romanization.json` | `KartuliRomanization.table`, `KartuliRomanization.archaic` |
| `data/translit/keyboard-georgian-qwerty.json` | `KeyboardLayout.unshifted`, `.shifted` |
| `tests/translit/romanize.json` | `kartuliRomanized(_:)` |
| `tests/translit/convert-keyboard-layout.json` | `kartuliKeyboardLayoutFixed(_:layout:)` |
| `data/numbers/cardinal.json` | `GeorgianNumerals` tables, `kartuliWordsRange` |
| `data/numbers/money.json` | `KartuliMoney.Currency` unit names |
| `data/numbers/alphabetic-numerals.json` | `AlphabeticNumerals` tables |
| `tests/numbers/cardinal-words.json` | `kartuliWords` |
| `tests/numbers/ordinal-words.json` | `kartuliOrdinalWords` |
| `tests/numbers/ordinal-short.json` | `kartuliOrdinalShort` |
| `tests/numbers/money-words.json` | `KartuliMoney.words(includeZeroMajor:includeZeroMinor:)` |
| `tests/numbers/alphabetic-numeral.json` | `kartuliAlphabeticNumeral(_:)` |
| `data/dates/months.json` | `KartuliMonth.table` |
| `data/dates/weekdays.json` | `KartuliWeekday.table` |
| `data/dates/relative-time.json` | `RelativeWords` |
| `data/dates/duration.json` | `DurationUnits` |
| `tests/dates/month-name.json`, `weekday-name.json` | `KartuliMonth.name(_:)`, `KartuliWeekday.name(_:)` |
| `tests/dates/format-date.json`, `format-time.json` | `kartuliFormatted(_:includesTime:timeZone:)`, `kartuliTime(timeZone:)` |
| `tests/dates/relative-time.json` | `kartuliRelative(to:numbers:timeZone:)` |
| `tests/dates/duration.json` | `kartuliDuration(seconds:style:)` |
| `data/format/price.json` | `KartuliMoney.Currency.symbol` |
| `data/format/phone-number.json` | `KartuliPhoneNumber.groups` |
| `tests/format/price.json` | `KartuliMoney.formatted(alwaysShowsMinor:)` |
| `tests/format/grouped.json` | `kartuliGrouped` |
| `tests/format/phone-number.json` | `KartuliPhoneNumber(_:)`, `formatted(_:)`, `e164` |
| `data/grammar/nouns.json` | `NounTables.classes`, `attachedEndings`, `knownStems` |
| `data/grammar/adjectives.json` | `NounTables.adjectiveForms` |
| `data/grammar/noun-stems.json` | `NounTables.formEndings`, `pluralMarker`, `droppedFinalVowels`, `minimumStemLength` |
| `tests/grammar/noun-form.json`, `plural.json` | `KartuliNoun.form(_:)`, `plural` |
| `tests/grammar/counted.json` | `kartuliCounted(_:_:numbers:)` |
| `tests/grammar/attached.json`, `adjective.json` | `kartuliAttached(_:)`, `kartuliAdjective(_:)` |
| `tests/grammar/noun-stems.json` | `kartuliNounStems` |
| `data/search/query-letters.json` | `SearchKeys.digraphs`, `singles`, `maxVariants` |
| `data/search/scoring.json` | `SearchScores` |
| `tests/search/key.json` | `KartuliSearch.key(for:)` |
| `tests/search/matches.json`, `score.json` | `KartuliSearch.matches(_:in:)`, `score(_:in:)` |
| `tests/search/rank.json` | `kartuliSearch(_:using:by:)` |
| `data/typography/quotes.json` | `GeorgianQuotes` |
| `data/dictionary/informal-letters.json` | `InformalLetters.units`, `singles` |
| `data/dictionary/extra-words.json` | merged into `words.tsv` by `rules/tools/build-dictionary.mjs` |
| `data/dictionary/words.tsv` | `KartuliWordList.shared` (bundled copy, see `data/dictionary/README.md`) |
| `tests/dictionary/from-informal-latin.json` | `kartuliFromInformalLatin(dictionary:)` |
| `tests/dictionary/informal-candidates.json` | `kartuliInformalCandidates(limit:dictionary:)` |
| `tests/typography/fix.json`, `issues.json` | `kartuliTypographyFixed(_:)`, `kartuliTypographyIssues` |
| `tests/typography/quoted.json`, `word-count.json` | `kartuliQuoted()`, `kartuliWordCount` |
| `tests/casing/uppercase.json`, `lowercase.json`, `contains-mtavruli.json` | `kartuliUppercased(georgian:)`, `lowercased()` (Swift; Mtavruli → Mkhedruli), `containsMtavruli` |
| `data/core/scripts.json` | `Unicode.Scalar.kartuliScript` ranges, normalization invisibles |
| `tests/core/scripts.json`, `contains-georgian.json`, `mixed-script-words.json` | `kartuliScripts`, `dominantKartuliScript`, `containsGeorgian`, `kartuliMixedScriptWords` |
| `tests/core/convert-script.json`, `normalize.json` | script conversions, `kartuliNormalized(_:)` |

`KartuliLint` stays Swift-only for now: its rules read files and configuration, not language data.
`KartuliLint` ჯერ მხოლოდ Swift-შია: მისი წესები ფაილებსა და კონფიგურაციას კითხულობს და არა ენის მონაცემებს.

## Test case files / ტესტების ფაილები

```json
{
  "function": "romanize",
  "description": { "en": "...", "ka": "..." },
  "source": "Lasha 2026-11-29",
  "cases": [
    { "input": "თბილისი", "expected": "tbilisi" },
    { "input": "წყალტუბო", "options": { "ejectiveMark": "apostrophe" }, "expected": "ts'q'alt'ubo" },
    { "input": "ჱ", "expected": "ey", "provisional": true, "note": "archaic letter" }
  ]
}
```

- `function` - a language-neutral name; each port maps it to its own API.
  ენაზე დამოუკიდებელი სახელი; თითოეული ვერსია მას თავის API-ს უკავშირებს.
- `input`, `expected` - any JSON value (usually a string or a number). / ნებისმიერი JSON მნიშვნელობა.
- `options` - optional; names and values are listed in `description`. / არასავალდებულო; სახელები `description`-შია.
- Dates and times are local times `"yyyy-MM-dd HH:mm[:ss]"` with an IANA `timeZone` (`Asia/Tbilisi`).
  თარიღები ადგილობრივი დროა `"yyyy-MM-dd HH:mm[:ss]"` IANA `timeZone`-ით (`Asia/Tbilisi`).
- `provisional: true` - ⚠️ not yet verified by Lasha. / ⚠️ ლაშას ჯერ არ გადაუმოწმებია.
- `note` - for people only. / მხოლოდ ადამიანებისთვის.

## Data files / ცხრილები

Each file has `description` (`en`, `ka`) and `source`. The rest is the table, in the simplest JSON that keeps
the order where order matters (arrays). JSON has no comments, so explanations go in `note` or `name` fields.

თითოეულ ფაილს აქვს `description` (`en`, `ka`) და `source`. დანარჩენი ცხრილია, უმარტივეს JSON-ში.
JSON-ში კომენტარი არ იწერება, ამიტომ ახსნა `note` ან `name` ველებშია.

## How Swift uses them / როგორ იყენებს Swift

- **Change rules only in JSON.** Then run the generator; it writes `swift/Sources/<Module>/SharedRules.generated.swift`:
  **წესები მხოლოდ JSON-ში იცვლება.** მერე გაუშვი generator; ის წერს `swift/Sources/<Module>/SharedRules.generated.swift`-ს:

  ```sh
  swift run --package-path swift/Tools/RulesGenerator rules-generator
  ```

  CI runs it with `--check` and fails if a generated file is out of date. Never edit the generated files.
  CI მას `--check`-ით უშვებს და ჩავარდება, თუ გენერირებული ფაილი ძველია. გენერირებულ ფაილებს ხელით ნუ შეცვლი.
- The library does **not** read JSON at run time: no Foundation, no resources, zero dependencies stay.
  ბიბლიოთეკა JSON-ს გაშვებისას **არ** კითხულობს: Foundation-ის, resource-ების და dependency-ების გარეშე.
- Swift tests read `rules/tests/**` through the `KartuliTestSupport` target (tests only). Tests named
  `Swift table = shared JSON` also read `rules/data/**` and check the generated tables.
  Swift-ის ტესტები `rules/tests/**`-ს `KartuliTestSupport` target-ით კითხულობს (მხოლოდ ტესტები).
  `Swift table = shared JSON` ტესტები `rules/data/**`-საც კითხულობს და გენერირებულ ცხრილებს ამოწმებს.
- Swift-only checks (types, default values, properties over all letters) stay in Swift tests.
  მხოლოდ Swift-ის შემოწმებები (ტიპები, ნაგულისხმევი მნიშვნელობები, ყველა ასოზე შემოწმება) Swift-ში რჩება.

## How TypeScript uses them / როგორ იყენებს TypeScript

- `js/scripts/generate-rules.mjs` writes `js/src/<module>/rules.generated.ts` from `rules/data/<module>/*.json`
  for every module that already has a folder in `js/src` (`cd js && npm run generate`; CI runs `check-generated`).
  `js/scripts/generate-rules.mjs` წერს `js/src/<module>/rules.generated.ts`-ს იმ მოდულებისთვის, რომლებსაც
  `js/src`-ში საქაღალდე აქვს (`cd js && npm run generate`; CI უშვებს `check-generated`-ს).
- TypeScript tests (`js/test/*.test.ts`) read `rules/tests/<module>/*.json`, and fail if a case file of a ported module
  is not used. / TypeScript-ის ტესტები `rules/tests`-ს კითხულობს და ჩავარდება, თუ გადმოტანილი მოდულის რომელიმე
  ფაილი არ არის გამოყენებული.

## How Kotlin uses them / როგორ იყენებს Kotlin

- `./gradlew generateRules` (in `kotlin/`) writes `kotlin/src/main/kotlin/<module>/SharedRules.generated.kt` from
  `rules/data/<module>/*.json` for every module that already has a folder in `kotlin/src/main/kotlin`; `./gradlew check`
  fails if a generated file is out of date. The library never reads JSON at run time.
  `./gradlew generateRules` (`kotlin/`-ში) წერს `SharedRules.generated.kt`-ს იმ მოდულებისთვის, რომლებსაც
  `kotlin/src/main/kotlin`-ში საქაღალდე აქვს; `./gradlew check` ჩავარდება, თუ გენერირებული ფაილი ძველია.
- Kotlin tests (`kotlin/src/test/kotlin`) read `rules/tests/<module>/*.json`, and fail if a case file of a ported module
  is not used. / Kotlin-ის ტესტები `rules/tests`-ს კითხულობს და ჩავარდება, თუ გადმოტანილი მოდულის რომელიმე ფაილი
  არ არის გამოყენებული.
