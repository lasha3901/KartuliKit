# kartuli-lint v0.2 - design / დიზაინი

Status: **draft for review** / სტატუსი: **განსახილველი დრაფტი**

Goal: check Georgian translations in `.xcstrings`, `.strings` and `.json` files - only Georgian-specific rules,
not grammar or spelling. v0.2 is a CLI; v0.3 adds a SwiftPM build plugin that shows the same warnings in Xcode.
მიზანი: ქართული თარგმანების შემოწმება - მხოლოდ ქართულთან დაკავშირებული წესები, არა გრამატიკა ან ორთოგრაფია.
v0.2-ში CLI; v0.3-ში build plugin, რომელიც იგივე გაფრთხილებებს Xcode-ში აჩვენებს.

## 1. Targets / target-ები

- `KartuliLint` (library): file readers, rules, report. Testable without the CLI. Depends on KartuliCore and
  KartuliTypography. ❓ L7 Foundation for JSON and files.
- `kartuli-lint` (executable): argument parsing by hand (no swift-argument-parser, zero dependencies).

## 2. Usage / გამოყენება

```sh
kartuli-lint Localizable.xcstrings
kartuli-lint Resources/ --config .kartuli-lint.json
kartuli-lint ka.lproj/Localizable.strings --format json
```

Output is in Xcode's format, so the v0.3 plugin can pass it through:
გამოსავალი Xcode-ის ფორმატშია:

```
Localizable.xcstrings:42: warning: [glossary] „ავარია“ → „საგზაო შემთხვევა“ (key: accident_title)
Localizable.xcstrings:57: warning: [quotes] "…" around Georgian text → „…“ (key: movie_name)
Localizable.xcstrings:88: error: [placeholders] %@ %d in English, %@ in Georgian (key: price_format)
```

Exit code: 0 no errors, 1 errors found, 2 bad input. / გასვლის კოდი: 0 - შეცდომა არ არის, 1 - არის, 2 - არასწორი შეყვანა.

## 3. Files / ფაილები

| format | Georgian value | source value |
|---|---|---|
| `.xcstrings` | `strings[key].localizations["ka"]` (incl. plural/device variations) | `sourceLanguage` value or the key |
| `.strings` | `ka.lproj/*.strings` | the same file in `en.lproj` (or `Base.lproj`) if present |
| `.json` | ❓ L5 | ❓ L5 |

## 4. Rules / წესები

| id | what | default |
|---|---|---|
| `glossary` | a term to avoid → the preferred term (from the glossary) | warning |
| `quotes` | `kartuliTypographyIssues`: "…", “…”, «…» around Georgian → „…“; unbalanced quotes | warning |
| `mixed-script` | `mixedScriptWords` (Latin/Cyrillic letters inside a Georgian word), with an allow-list (`iPhone`) | warning |
| `untranslated` | no Georgian value, or ❓ L4 | warning |
| `placeholders` | `%@ %d %lld %1$@ {name}` differ between source and Georgian (count, type, order of positional ones) | error |
| `em-dash` | ❓ L3 | off |

## 5. Config / კონფიგურაცია (`.kartuli-lint.json`)

```json
{
  "language": "ka",
  "rules": { "glossary": "warning", "quotes": "warning", "mixed-script": "warning",
             "untranslated": "warning", "placeholders": "error", "em-dash": "off" },
  "allow": ["iPhone", "iPad", "App Store", "Right of Way"],
  "glossary": [
    { "avoid": ["ავარია"], "prefer": "საგზაო შემთხვევა", "note": "DMV terminology" }
  ]
}
```

Glossary matching uses ❓ L2. The starting glossary comes from Lasha. / საწყის გლოსარიუმს Lasha მოგვცემს.

---

## Questions / კითხვები ❓

- **L1.** გლოსარიუმის ფორმატი: მხოლოდ JSON (dependency-ის გარეშე ყველაზე მარტივია), თუ YAML-იც გინდა? YAML-ისთვის
  dependency-ის გარეშე პატარა parser-ის დაწერა მომიწევს (მხოლოდ მარტივი სიები და key: value).
- **L2.** ქართული სიტყვები ბრუნვით იცვლება: „ავარია“, „ავარიის“, „ავარიაში“, „ავარიით“. როგორ ვიპოვოთ?
  შემოთავაზება: გლოსარიუმის ჩანაწერი სიტყვის დასაწყისად (ფუძედ) ითვლება - `ავარი` იპოვის ყველა ფორმას; ან
  ჩანაწერში ყველა ფორმა ჩამოთვლი. რომელი გირჩევნია?
- **L3.** em dash: შენი ტექსტებისთვის lint-მა გააფრთხილოს (ნაგულისხმევად გამორთული), თუ საერთოდ არ შევამოწმოთ?
- **L4.** „გაუთარგმნელი“ რას ნიშნავს: (ა) ქართული მნიშვნელობა არ არის; (ბ) ინგლისურის იდენტურია;
  (გ) ქართული ასო საერთოდ არ აქვს (მაგალითად „OK“). რომელი ჩავთვალოთ და რა გამონაკლისები?
- **L5.** `.json` ლოკალიზაციის ფაილები შენს აპებში როგორი სტრუქტურისაა? ბრტყელი (`{"key": "მნიშვნელობა"}`),
  ჩადგმული (`{"screen": {"title": "..."}}`), თუ სხვა? მაგალითი რომ მომცე, საუკეთესო იქნება.
- **L6.** რომელი წესი იყოს error (build-ს აჩერებს v0.3-ში) და რომელი warning? შემოთავაზება: placeholders - error,
  დანარჩენი - warning.
- **L7.** KartuliLint-ში Foundation (JSON-ისა და ფაილების წასაკითხად) დასაშვებია? Foundation toolchain-ის ნაწილია
  და არა გარე dependency; ბიბლიოთეკის სხვა მოდულები Foundation-ის გარეშე რჩება.
- **L8.** გლოსარიუმის საწყისი წესები: რამდენიმე წყვილი („ავარია“ → „საგზაო შემთხვევა“ და სხვა), რომ ტესტებში
  რეალური მაგალითები ჩავწერო.
