# CLAUDE.md - KartuliKit

Open-source Swift package for Georgian language support, by Lasha Gogsadze (LashaSoft).
ქართული ენის მხარდაჭერის Swift პაკეტი. ავტორი: ლაშა გოგსაძე (LashaSoft).

## Hard rules / მკაცრი წესები

1. **Never invent a Georgian language rule.** If unsure (spelling, grammar, romanization, numbers), ask Lasha
   (native speaker) and write the question into `docs/API-v0.1.md` → "Open questions". Provisional choices are
   marked `⚠️ Provisional` in code and docs.
2. **Every language rule has a Swift Testing test with real Georgian examples.**
3. In Georgian text: short hyphen ` - `, never an em dash `—`; quotes „ასე“.
4. Glossary terms come from Lasha (e.g. „საგზაო შემთხვევა“, not „ავარია“).
5. Iterative work, small PRs, no big rewrites. Share API design before writing a lot of code.
6. Talk to Lasha in Georgian.

## Tech / ტექნიკა

- Swift 6 language mode, `swift-tools-version: 6.0`, SwiftPM, **zero dependencies**.
- Platforms: iOS 15+, macOS 12+, Linux. No Foundation in Core/Casing/Translit/Numbers.
  SwiftUI only behind `#if canImport(SwiftUI)`.
- One target + one library product per module. Tests: one test target per module, `import Testing`.
- Public API: extensions on `StringProtocol` / `BinaryInteger`, all types `Sendable`.
  Naming (1.0 API review, Lasha 2026-11-30): every public type starts with `Kartuli`; every member we add to a
  Swift/Apple type (String, Int, Character, Unicode.Scalar, Date, Sequence, View, EnvironmentValues) starts with
  `kartuli`, except the Bool checks `isGeorgianLetter`, `containsGeorgian`, `containsMtavruli`. Members of our own
  types have no prefix (`KartuliMoney.words()`). Helpers only other modules need are `package`, not `public`.
- TypeScript port (`js/`): same names as Swift 1.0 (Lasha 2026-12-01): a member on String/Int becomes a function
  taking the value first (`kartuliRomanized("თბილისი")`), argument labels become an options object; ESM, zero
  runtime deps, Node 18+ and browsers; one subpath export per module (`kartulikit/core`).
- Kotlin port (`kotlin/`): one Kotlin/JVM library `com.lashasoft:kartulikit` (Java 8 bytecode, Android minSdk 21),
  zero runtime deps, package per module (`com.lashasoft.kartulikit.core`); Swift names as extensions
  (`"თბილისი".kartuliRomanized()`), labels become named parameters, enum cases UPPER_CASE (`KartuliScript.MKHEDRULI`).
- Comments and DocC comments are **bilingual**: English line, then Georgian line.
- License Apache-2.0. Stable since 1.0.0 on all three platforms (Swift tag 1.0.0; npm and Maven 1.0.0, Lasha 2026-12-03):
  semantic versioning, no breaking API change before 2.0.

## Commands

```sh
swift build
swift test
swift test --filter KartuliNumbersTests
# After changing rules/data/*.json (never edit SharedRules.generated.swift by hand):
swift run --package-path swift/Tools/RulesGenerator rules-generator
# TypeScript port (npm package `kartulikit`, folder js/):
cd js && npm install && npm test        # npm run generate after changing rules/data/*.json
# Kotlin port (folder kotlin/, JDK 17+):
cd kotlin && ./gradlew check            # ./gradlew generateRules after changing rules/data/*.json
# Linux check without a local toolchain:
docker run --rm -v "$PWD":/w -w /w swift:6.0-noble swift test
```

CI: `.github/workflows/ci.yml` (macOS 15 + Xcode 16.4 incl. iOS Simulator build; DocC build that fails on
broken links; Linux Swift 6.0 and 6.1; skipped when only js/ changes) and `.github/workflows/typescript.yml`
(Node 18 and 22; runs when js/ or rules/ change) and `.github/workflows/kotlin.yml` (JDK 17 and 21; kotlin/ or rules/); `.github/workflows/kotlin-publish.yml` (manual, Maven Central via vanniktech plugin, secrets by Lasha). GitHub: `lasha3901/KartuliKit`. PRs via `gh api` REST (GraphQL is blocked).

## Layout

```
Package.swift             at the root (SwiftPM needs it there); targets point into swift/ with path:
swift/Sources/KartuliCore       scripts, mixed-script words, Mtavruli/Khutsuri conversion, normalization
swift/Sources/KartuliCasing     kartuliUppercased(georgian:), SwiftUI KartuliText + .kartuliUppercasing(_:)
swift/Sources/KartuliTranslit   National romanization 2002, Georgian QWERTY layout fix
swift/Sources/KartuliNumbers    words (vigesimal), ordinals, KartuliMoney, alphabetic numerals
swift/Sources/KartuliSearch     search keys, keyboard-layout queries, prefix + typos, ranking (v0.2)
swift/Sources/KartuliTypography quotes „…“, word count, KartuliTypographyIssue (v0.2)
swift/Sources/KartuliDates      month/weekday forms, long date, 24h time, relative time, durations (v0.3)
swift/Sources/KartuliFormat     prices „1 234.50 ₾“, KartuliPhoneNumber (v0.3)
swift/Sources/KartuliGrammar    KartuliNoun cases/postpositions, plural, kartuliCounted, kartuliAttached (v0.4)
swift/Sources/KartuliDictionary informal Latin → Georgian with words.tsv (after 1.0; Foundation, bundled resource)
swift/Sources/KartuliLint       readers (.xcstrings, .strings), rules, glossary JSON/YAML, config (v0.2)
swift/Sources/kartuli-lint      CLI, hand-written argument parsing (v0.2)
swift/Plugins/KartuliLintPlugin build tool plugin (SwiftPM + Xcode), stamp file output (v0.3)
swift/Plugins/KartuliLintCommand `swift package kartuli-lint` (v0.3)
swift/Examples/LintPluginSample sample package that CI builds to check the plugin
rules/                    shared JSON: data/<module>/*.json tables, tests/<module>/*.json cases (see rules/README.md)
swift/Tests/KartuliTestSupport  loads rules/ JSON for Swift tests (Foundation, tests only)
js/                       TypeScript port (npm `kartulikit`): src/<module>/, test/ reads rules/tests, scripts/generate-rules.mjs
kotlin/                   Kotlin port (Gradle): src/main/kotlin/<module>/, src/test/kotlin reads rules/tests
swift/Tools/RulesGenerator generates swift/Sources/*/SharedRules.generated.swift from rules/data (CI: --check)
docs/API-v0.1.md          API design, confirmed decisions, open questions
docs/HANDOFF.md           status and next steps
```

## Confirmed language rules (Lasha, 2026-11-29)

- Romanization: National System 2002, **without** ejective apostrophes by default (`tsqaltubo`);
  `.nationalWithApostrophes` gives `ts'q'alt'ubo`; apostrophe is ASCII `'`.
- No Georgian letter may remain in romanized output. Archaic letters by pronunciation (⚠️ provisional):
  ჱ ey, ჲ y, ჳ w, ჴ q, ჵ o, ჶ f, ჷ e, ჹ g, ჼ n; ჸ ჺ ჽ ჾ ჿ dropped. Khutsuri romanized like Mkhedruli.
- Mtavruli is never a "first capital letter". Whole words/phrases only, for emphasis (headings): ᲗᲑᲘᲚᲘᲡᲘ.
  Mtavruli → whole-word uppercase Latin (`TBILISI`). `kartuliUppercased()` gives Mtavruli by default
  (when Latin is uppercased, Georgian is too); `.preserve` keeps Mkhedruli. Khutsuri keeps Unicode casing (ⴀ ↔ Ⴀ).
- Georgian QWERTY: Shift changes only რ→ღ, წ→ჭ, ტ→თ, ს→შ, ჯ→ჟ, ზ→ძ, ც→ჩ; same on macOS and iOS.
- Informal Latin → Georgian needs a word list (`kudi` = ქუდი or კუდი): KartuliDictionary, see D1-D5 below.
- Numbers: ნული; ოცდაერთი; ოცდათხუთმეტი; ას ერთი; ათას ცხრაას ოთხმოცდახუთი; ათასი; ორი ათასი; მილიონი;
  მილიარდი; ტრილიონი (max 999 999 999 999 999); მინუს ხუთი.
- Ordinals: პირველი, მეორე, ოცდამეერთე, მეასე, ას პირველი, მეათასე, მეორიათასე, მესამიათასე, მეოცდაერთიათასე,
  მემილიონე, მეორიმილიონე. Short: 1-ლი, მე-2, 21-ე (not მე-21), 101-ე.
- Money: a zero part is omitted by default ("ხუთი ლარი", "ოცდაათი თეთრი"); `includeZeroMajor` / `includeZeroMinor`.
  Singular noun after a number (ხუთი ლარი).
- Search (v0.2): without a dictionary თ/ტ ქ/კ ფ/პ ჩ/ჭ ც/წ both match; query letters = Georgian layout incl. Shift,
  plus x=ხ g=ღ dj=ჯ y=ყ w=წ/ჭ; prefix on; typos 0/1/2 by length (1-3/4-7/8+); no Cyrillic; noun forms since v0.4 (see G8 below).
- Typography (v0.2): quotes „ “ also nested; fix "…" “…” «…» only if the content has Georgian; '…' untouched;
  dashes are never changed (an em dash in original text stays); never change spacing. Not a grammar tool:
  only Georgian-specific rules. The "no em dash" rule is for text we write ourselves.
  Word count as in English (hyphen joins, digits = one word).
- Lint (v0.2, L1-L8 on 2026-11-30): glossary in JSON and YAML; `ავარი*` = stem prefix, no `*` = exact word;
  glossary only warns, never rewrites (case forms need v0.4); em-dash rule off by default (opt-in warning);
  untranslated = empty/missing, or letters but no Georgian letter (except no letters, or `allow` words);
  only placeholders are errors; Foundation allowed in KartuliLint; JSON translation files postponed
  (Lasha has some, ask for a sample); built-in glossary opt-in, starting list approved by Lasha (Glossary.builtin).
- Dates (v0.3, D1-D6 on 2026-11-30): long date „2026 წლის 30 ნოემბერი“ (option „30 ნოემბერი, 2026“);
  month forms -ის -ს -ში -მდე -დან (ნოემბრის ნოემბერს ნოემბერში ნოემბრამდე ნოემბრიდან; აგვისტოს = -ის and -ს);
  weekday forms -ის -ს -ობით -მდე -დან, no -ში (კვირა: კვირის კვირას კვირაობით კვირამდე კვირიდან);
  relative: ახლახან/ახლავე, N წუთის წინ/წუთში, საათის, გუშინ/ხვალ, გუშინწინ/ზეგ, დღის/დღეში, კვირის/კვირაში,
  თვის/თვეში, წლის წინ / წელიწადში; „1 საათის წინ“ with the digit; digits default, words option
  (past „ხუთი წუთის წინ“, future drops final ი: „ორ წელიწადში“, „ხუთ წუთში“, „რვა წუთში“);
  durations „1 საათი, 5 წუთი და 30 წამი“, zero parts omitted, short „1 სთ 5 წთ 30 წმ“, „2 დღ“; 24h „09:05“, no AM/PM.
- Format (v0.3, F1-F5 on 2026-11-30): prices „1 234.50 ₾“ (point, no-break space, sign after for ₾ $ €),
  whole „5 ₾“ (option „5.00 ₾“); mobile „+995 555 12 34 56“ / „555 12 34 56“; Tbilisi „+995 32 2 12 34 56“ /
  „032 2 12 34 56“; regions „+995 422 27 12 34“ / „0422 27 12 34“; input with dashes is accepted,
  output NEVER has dashes (systems don't read them as phone numbers).
- Grammar (v0.4, G1-G10 on 2026-11-30): cases except vocative; postpositions -ში -ზე -თან -დან -მდე -თვის;
  ფაილი: ფაილმა ფაილს ფაილის ფაილით ფაილად ფაილში ფაილზე ფაილთან ფაილიდან ფაილამდე ფაილისთვის;
  -ა/-ე drop before ის ით იდან (მანქანის, ხის); -ო/-უ: რადიოს (gen), რადიოთი, რადიოდან; vowel-losing stems never
  guessed (built-in months list or `syncopatedStem:`); plural only -ები; „5 ფაილში“, „ხუთ ფაილში“, „ხუთი ფაილის“;
  Latin words and numbers with a hyphen (iPhone-ზე, 5-ში, 2026-ის); „1 ფაილი“ (G5). Extra forms confirmed in PR #13
  review (მანქანასთან, ხისთვის, რადიოსთვის, ნოემბრით, ხეები, ხუთმა ფაილმა, iPhone-იდან ...: MoreFormsTests).
  Open: G10 no source yet.
- Adjectives (G9, A1-A3 on 2026-11-30): before a noun an -ი adjective changes like a number word: დიდი ფაილი, დიდმა
  ფაილმა, დიდ ფაილს/ფაილად/ფაილში/ფაილზე/ფაილთან/ფაილამდე, დიდი ფაილის/ფაილით/ფაილიდან/ფაილისთვის; no syncope
  (წითელი ვაშლის); other vowels never change (მწვანე ხემ, მეორე ფაილში); no plural (დიდ ფაილებში); each adjective
  agrees (დიდ ახალ ფაილში, ხუთ დიდ ფაილში).
- Search word forms (G8, S1-S4 on 2026-11-30): `matchesWordForms` on by default (ბანკი/ბანკა may meet);
  stems at least 3 letters; Latin queries too (tbilisshi); plural too (ფაილებში → ფაილი). Score 0.85
  (below prefix 0.9). Only ა ე ი drop as final vowels (ო უ never: no vocative თბილისო).
- Informal Latin → Georgian (KartuliDictionary, D1-D5 on 2026-12-01): word list = Hunspell ka ∪ Irakli frequency
  forms seen ≥50 times (rules/data/dictionary/words.tsv, credits in NOTICE); letters as in search plus tch=ჭ;
  most frequent fitting word wins; not in list → letter by letter t→თ k→ქ p→პ ch→ჩ ts→ც tch→ჭ f→ფ; a word with a
  digit or an inner capital (iPhone, MP3, OK) stays Latin, except Shift letters C J R S T W Z when the word is in the
  list (mSvenieri → მშვენიერი, Lasha 2026-12-01; iTunes stays); npm/Kotlin as separate packages `kartulikit-dictionary`;
  hand-added forms in rules/data/dictionary/extra-words.json (ოკ for ok).
- Alphabetic numerals: 1...10 000 (ა ... ჵ), Mkhedruli default, Asomtavruli option, no karagma.
