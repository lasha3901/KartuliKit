# KartuliDictionary: informal Latin → Georgian (after 1.0) / ლათინურიდან ქართულად (1.0-ის შემდეგ)

Status: **confirmed** (D1-D5, Lasha 2026-12-01). Swift done; npm and Kotlin next. Not part of 1.0; 1.0 behavior does not change.
სტატუსი: **დადასტურებულია** (D1-D5). Swift მზადაა; შემდეგ npm და Kotlin. 1.0-ში არ შედის; 1.0-ის ქცევა არ იცვლება.

## Problem / პრობლემა

Georgian typed in Latin letters („gamarjoba, rogor xar?“) cannot be turned into Georgian letter by letter, because
`kudi` can be ქუდი or კუდი, `chiti` ჩიტი or ჩითი (see API-v0.1 §3.3, T6). We need a word list with
frequencies.

ლათინური ასოებით აკრეფილ ქართულს ასო-ასო ვერ გადავიყვანთ, რადგან `kudi` შეიძლება იყოს ქუდიც და კუდიც. საჭიროა სიტყვების
სია სიხშირეებით.

## Data / მონაცემები (approved by Lasha 2026-12-01)

| Source / წყარო | What / რა | License / ლიცენზია |
|---|---|---|
| Hunspell ka, [gamag/ka_GE.spell](https://github.com/gamag/ka_GE.spell) (npm `dictionary-ka` 2.0.0) | ~142k forms, no frequencies | MIT; built from [bumbeishvili/GeoWordsDatabase](https://github.com/bumbeishvili/GeoWordsDatabase) (MIT) and [Crúbadán](http://crubadan.org/languages/ka) by Kevin Scannell (CC-BY 4.0) |
| [irakli97/Frequency_Dictionary_GE_363_202](https://github.com/irakli97/Frequency_Dictionary_GE_363_202) | ~363k forms with counts | MIT (merged from bumbeishvili and sandrinio1 lists; Lasha accepted that the second one's license is unknown) |

Hunspell alone misses very common forms (არის, უნდა, კარგად, თბილისში), so the list is
**Hunspell ∪ Irakli forms seen at least 50 times**, each with its Irakli count:
about 200k forms, ~6 MB as plain text, ~1.1 MB gzip. Credits go into `NOTICE` and the README.

მარტო Hunspell-ს ხშირი ფორმები აკლია (არის, უნდა, კარგად, თბილისში), ამიტომ სია = Hunspell ∪ ირაკლის
სიის ფორმები, რომლებიც მინიმუმ 50-ჯერ გვხვდება; დაახლოებით 200 ათასი ფორმა.

## API (Swift; TypeScript and Kotlin use the same names / იგივე სახელები)

```swift
import KartuliDictionary

"gamarjoba, rogor xar?".kartuliFromInformalLatin()   // "გამარჯობა, როგორ ხარ?"
"kudi".kartuliInformalCandidates(limit: 5)           // ["ქუდი", "კუდი"]  (most frequent first)
"tbilisshi".kartuliFromInformalLatin()               // "თბილისში"

KartuliWordList.shared.contains("ქუდი")            // true
KartuliWordList.shared.frequency(of: "ქუდი")       // 4561
```

- A Latin word becomes all Georgian words whose letters fit (D1), and the most frequent one wins.
  ლათინური სიტყვიდან ვიღებთ ყველა ქართულ სიტყვას, რომელიც ასოებით ერგება, და ვირჩევთ ყველაზე ხშირს.
- Punctuation, digits and spaces stay as they are. Georgian text stays as it is.
  პუნქტუაცია, ციფრები და გამოტოვებები არ იცვლება; ქართული ტექსტი არ იცვლება.

TypeScript: `kartuliFromInformalLatin("kudi")`, `kartuliInformalCandidates("kudi", { limit: 5 })`.
Kotlin: `"kudi".kartuliFromInformalLatin()`, `"kudi".kartuliInformalCandidates(limit = 5)`.

## Shipping / მიწოდება

- One data file `rules/data/dictionary/words.tsv` (`form<TAB>count`), the single source for all ports.
  ერთი მონაცემების ფაილი ყველა პლატფორმისთვის.
- Swift: new target + product `KartuliDictionary` (depends on KartuliTranslit for the letter table), data as a
  SwiftPM resource, read with Foundation (allowed here like in KartuliLint). Apps that don't import it pay nothing.
- npm and Kotlin: see D4.

## Questions / კითხვები

- **D1.** Which Latin letters mean what? Recommendation: the same table as search (`rules/data/search/query-letters.json`,
  confirmed 2026-11-29): digraphs ch sh kh gh ts dz zh dj, x=ხ, w=წ/ჭ, y=ყ, q=ყ/ქ, c=ც, f=ფ, g=გ/ღ,
  t=თ/ტ, k=ქ/კ, p=ფ/პ, and the Shift letters R W T S J Z C.
- **D2.** A word that is not in the list (a name, a rare form). Recommendation: convert it letter by letter
  with the first choice of each letter (t→თ, k→ქ, p→ფ, ch→ჩ, ts→ც, g→გ, q→ყ, w→წ) - which of the pair should be
  first is Lasha's call. Other option: leave it in Latin.
- **D3.** Mixed text with English words (iPhone, ok, OK). Recommendation: a word with a capital letter after
  the first one or with a digit (iPhone, MP3) stays Latin; everything else is converted (ok → ოკ: Lasha added ოკ to the list by hand, `extra-words.json`).
- **D4.** npm and Kotlin packaging. Recommendation: separate packages so the main ones stay small:
  npm `kartulikit-dictionary`, Maven `com.lashasoft:kartulikit-dictionary`. Other option: npm subpath
  `kartulikit/dictionary` (every install downloads +1 MB).
- **D5.** Size: forms seen at least 50 times (~200k forms, ~1.1 MB gzip). Recommendation: yes. Smaller option:
  at least 200 times (~169k forms, ~0.9 MB gzip; Hunspell words always stay).

## Answers / პასუხები (Lasha, 2026-12-01)

- D1: yes, the search letters („კი“).
- D2: convert letter by letter with t→თ, k→ქ, p→პ, ch→ჩ, ts→ც; ჭ comes from `tch` rather than `ch`
  („ჭ უფრო გადადის არა ch-დან არამედ tch-დან“), so `tch` = ჭ is added; f→ფ.
- D3: yes („კი“).
- D4: separate packages („ცალკე“): npm `kartulikit-dictionary`, Maven `com.lashasoft:kartulikit-dictionary`.
- D5: at least 50 („50“).
- D3 addition (Lasha, 2026-12-01): Shift letters inside a word work like on the Georgian keyboard, as in
  KartuliTranslit (`mSvenieri` → მშვენიერი). A word whose inner capitals are all C J R S T W Z is converted when a
  list word fits; otherwise it stays Latin (`iTunes`). Other inner capitals still keep the word Latin (`iPhone`).
  D3-ის დამატება: Shift-ის ასოები სიტყვის შიგნით ქართული განლაგებით იკითხება (`mSvenieri` → მშვენიერი), თუ სიტყვა სიაშია.

Implementation notes / განხორციელება:
- A Latin word may be split into units in every way (`ts` = ც/წ, or ტ/თ + ს), the list decides; `tch` also
  allows თ/ტ + ჩ/ჭ. Ties in frequency: code point order.
- Letters: `rules/data/dictionary/informal-letters.json`; the first letter of each list is the D2 choice.
- The word list type is `KartuliWordList` (not `KartuliDictionary`, so it does not share the module name).
- Swift reads a bundled copy of `words.tsv` (SwiftPM resources must be inside the target folder); a test
  checks it equals `rules/data/dictionary/words.tsv`.
