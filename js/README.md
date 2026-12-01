# kartulikit (TypeScript / JavaScript)

**Georgian language support for the web and Node.js.** The TypeScript port of the
[KartuliKit](https://github.com/lasha3901/KartuliKit) Swift package: same rules, same names, same tests.

**ქართული ენის მხარდაჭერა ვებისა და Node.js-ისთვის.** [ქართული სექცია ↓](#ქართულად)

> [!WARNING]
> **Not on npm yet.** All language modules are ported; the package will be published after a review.
>
> **npm-ზე ჯერ არ არის.** ენის ყველა მოდული გადმოტანილია; პაკეტი გამოქვეყნდება შემოწმების შემდეგ.

- TypeScript types included, ESM, **zero dependencies**
- Browsers and Node.js 18+
- Import only the module you need: `kartulikit/core`, `kartulikit/casing` ...
- Every language rule passes the shared test cases in [`rules/tests`](../rules/tests), like the Swift package
- Apache-2.0

## Usage

```ts
import { kartuliConverted, kartuliNormalized, containsGeorgian } from "kartulikit/core";
import { kartuliUppercased } from "kartulikit/casing";
import { kartuliRomanized, kartuliKeyboardLayoutFixed } from "kartulikit/translit";
import { kartuliWords, kartuliOrdinalWords, KartuliMoney } from "kartulikit/numbers";
import { formatted, KartuliPhoneNumber } from "kartulikit/format";
import { kartuliFormatted, kartuliRelative, kartuliDuration } from "kartulikit/dates";
import { kartuliTypographyFixed, kartuliWordCount } from "kartulikit/typography";
import { KartuliNoun, kartuliCounted } from "kartulikit/grammar";
import { kartuliMatches, kartuliSearch } from "kartulikit/search";

kartuliConverted("ᲗᲑᲘᲚᲘᲡᲘ", "mkhedruli");                     // "თბილისი"
kartuliNormalized("ᲗᲑᲘᲚᲘ​ᲡᲘ");                            // "თბილისი"
containsGeorgian("iPhone-ის ეკრანი");                          // true
kartuliUppercased("Save შენახვა");                             // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
kartuliUppercased("iPhone-ის ეკრანი", { georgian: "preserve" }); // "IPHONE-ის ეკრანი"
kartuliRomanized("წყალტუბო");                                  // "tsqaltubo"
kartuliRomanized("წყალტუბო", { ejectiveMark: "apostrophe" });  // "ts'q'alt'ubo"
kartuliKeyboardLayoutFixed("saqarTvelo", "latinToGeorgian");   // "საქართველო"
kartuliWords(1985);                                            // "ათას ცხრაას ოთხმოცდახუთი"
kartuliOrdinalWords(21);                                       // "ოცდამეერთე"
new KartuliMoney(5, 30, "lari").words();                       // "ხუთი ლარი და ოცდაათი თეთრი"
formatted(new KartuliMoney(1234, 50, "lari"));                 // "1 234.50 ₾" (no-break spaces)
KartuliPhoneNumber.parse("555-12-34-56")?.formatted();         // "+995 555 12 34 56"
kartuliFormatted(new Date(), { timeZone: "Asia/Tbilisi" });    // "2026 წლის 1 დეკემბერი"
kartuliRelative(fiveMinutesAgo);                               // "5 წუთის წინ"
kartuliDuration(3930);                                         // "1 საათი, 5 წუთი და 30 წამი"
kartuliTypographyFixed('ფილმი "მამა"');                        // "ფილმი „მამა“"
kartuliWordCount("iPhone-ის ეკრანი 6.1 დიუმია");               // 4
new KartuliNoun("ფაილი", { adjectives: ["დიდი"] }).form("inside"); // "დიდ ფაილში"
new KartuliNoun("ნოემბერი").form("genitive");                  // "ნოემბრის"
kartuliCounted(5, new KartuliNoun("ფაილი"), "inside", { numbers: "words" }); // "ხუთ ფაილში"
kartuliMatches("თბილისი", "tbilisshi");                        // true
kartuliSearch(["ბათუმი", "თბილისი"], "Tbilisi");               // ["თბილისი"]
```

Names follow the Swift 1.0 API: a Swift member on `String` becomes a function that takes the text first
(`"თბილისი".kartuliRomanized()` → `kartuliRomanized("თბილისი")`), and Swift argument labels become an
options object.

## Modules

| Import | Swift module | Status |
|---|---|---|
| `kartulikit/core` | `KartuliCore` | ✅ |
| `kartulikit/casing` | `KartuliCasing` (without SwiftUI) | ✅ |
| `kartulikit/translit` | `KartuliTranslit` | ✅ |
| `kartulikit/numbers` | `KartuliNumbers` | ✅ |
| `kartulikit/format`, `kartulikit/dates` | `KartuliFormat`, `KartuliDates` | ✅ |
| `kartulikit/typography` | `KartuliTypography` | ✅ |
| `kartulikit/search` | `KartuliSearch` | ✅ |
| `kartulikit/grammar` | `KartuliGrammar` | ✅ |

`kartuli-lint` stays Swift-only.

## Development

```sh
cd js
npm install
npm test               # type check + shared cases from rules/tests
npm run generate       # after changing rules/data/*.json (never edit rules.generated.ts by hand)
npm run build          # dist/
```

## ქართულად

KartuliKit-ის TypeScript ვერსია ვებისა და Node.js-ისთვის. წესები, სახელები და ტესტები იგივეა, რაც Swift-ში:
ორივე ვერსია ერთსა და იმავე [`rules/`](../rules) JSON-ს იყენებს.

- TypeScript ტიპები, ESM, **dependency-ების გარეშე**
- ბრაუზერები და Node.js 18+
- შემოიტანე მხოლოდ საჭირო მოდული: `kartulikit/core`, `kartulikit/casing` ...
- სახელები Swift 1.0-ის მსგავსია: `"თბილისი".kartuliRomanized()` → `kartuliRomanized("თბილისი")`

წესები მხოლოდ `rules/data/*.json`-ში იცვლება; მერე `npm run generate` (`rules.generated.ts` ხელით არ იცვლება).
