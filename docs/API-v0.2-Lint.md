# kartuli-lint v0.2 - design / დიზაინი

Status: **decided and implemented** (L1-L8 answered 2026-11-30) / სტატუსი: **გადაწყვეტილია და დაწერილია**

Goal: check Georgian translations in `.xcstrings` and `.strings` files (`.json` later) - only Georgian-specific rules,
not grammar or spelling. v0.2 is a CLI; v0.3 adds a SwiftPM build plugin that shows the same warnings in Xcode.
მიზანი: ქართული თარგმანების შემოწმება - მხოლოდ ქართულთან დაკავშირებული წესები, არა გრამატიკა ან ორთოგრაფია.
v0.2-ში CLI; v0.3-ში build plugin, რომელიც იგივე გაფრთხილებებს Xcode-ში აჩვენებს.

## 1. Targets / target-ები

- `KartuliLint` (library): file readers, rules, report. Testable without the CLI. Depends on KartuliCore and
  KartuliTypography. Uses Foundation for JSON and files (L7).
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
| `.json` | postponed after v0.2 (L5): key → text, nested groups, path `settings.title` | - |

## 4. Rules / წესები

| id | what | default |
|---|---|---|
| `glossary` | a term to avoid → the term to use; `ავარი*` = every word starting with `ავარი`, no `*` = exact word; never rewrites (L2) | warning |
| `quotes` | `kartuliTypographyIssues`: "…", “…”, «…» around Georgian → „…“; unbalanced quotes | warning |
| `mixed-script` | `mixedScriptWords` (Latin/Cyrillic letters inside a Georgian word), with an allow-list (`iPhone`) | warning |
| `untranslated` | missing or empty, or letters but no Georgian letter; not when there are no letters (`%d / %d`) or only `allow` words (L4) | warning |
| `placeholders` | `%@ %d %lld %1$@ {name}` differ between source and Georgian (count, type, order of positional ones) | error |
| `em-dash` | `—` in Georgian text → short hyphen; opt-in (L3) | off |

## 5. Config / კონფიგურაცია (`.kartuli-lint.json`)

```json
{
  "language": "ka",
  "rules": { "glossary": "warning", "quotes": "warning", "mixed-script": "warning",
             "untranslated": "warning", "placeholders": "error", "em-dash": "off" },
  "allow": ["iPhone", "iPad", "App Store", "Right of Way"],
  "builtinGlossary": true,
  "glossaryFiles": ["kartuli-glossary.yaml"],
  "glossary": [
    { "avoid": ["ავარი*"], "use": "საგზაო შემთხვევა", "note": "DMV terminology" }
  ]
}
```

Glossary file (`.json` or `.yaml`) / გლოსარის ფაილი:

```yaml
- avoid: "ავარი*"
  use: "საგზაო შემთხვევა"
- avoid: [დასეივებ*, სეივ*]
  use: შენახვა
```

The built-in glossary (`"builtinGlossary": true` or `--builtin-glossary`) is a small starting list of
very general pairs approved by Lasha: დასეივება → შენახვა, დადილითება → წაშლა, დაქენსელება → გაუქმება,
დაშეარება → გაზიარება, დალოგინება → შესვლა, დაუნლოადი → ჩამოტვირთვა, აფლოადი → ატვირთვა,
აფდეითი → განახლება, სეთინგები → პარამეტრები. Each project brings its own glossary for everything else.

---

## Decisions / გადაწყვეტილებები (Lasha, 2026-11-30)

- **L1.** Glossary in JSON and YAML (small built-in YAML subset, no dependency).
- **L2.** `ავარი*` matches every word that starts with the stem; without `*` only the exact word. Warn only:
  the right case form of the replacement needs Grammar (v0.4).
- **L3.** em-dash rule exists, off by default, opt-in warning.
- **L4.** Untranslated: missing, empty, or letters without any Georgian letter. Exceptions: no letters at all,
  `allow` words (brands).
- **L5.** `.json` translation files postponed after v0.2; Lasha will share a sample.
- **L6.** Only `placeholders` is an error; every level can be changed in `.kartuli-lint.json`.
- **L7.** Foundation is allowed in KartuliLint.
- **L8.** Each project brings its own glossary; a small opt-in built-in glossary of very general pairs (above).

## Build plugin (v0.3) / build plugin

- `KartuliLintPlugin` (build tool plugin): one command per target over its `.xcstrings` and `ka.lproj/*.strings`,
  with `--stamp` as output, so it reruns only when a localization file or `.kartuli-lint.json` changes.
  Config: `.kartuli-lint.json` in the target folder, else the package root (Xcode: the project folder).
- `KartuliLintCommand`: `swift package kartuli-lint [options] [paths]`, whole package by default.
- `swift/Examples/LintPluginSample` is built in CI on macOS and Linux; the build must show the glossary warning.

