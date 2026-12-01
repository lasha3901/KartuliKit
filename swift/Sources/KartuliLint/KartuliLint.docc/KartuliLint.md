# ``KartuliLint``

Checks Georgian translations in `.xcstrings` and `.strings` files.

ამოწმებს ქართულ თარგმანებს `.xcstrings` და `.strings` ფაილებში.

## Overview

Only Georgian-specific rules: KartuliKit is not a grammar or spelling tool. Placeholder mistakes are errors
(they can crash the app); everything else is a warning. The `kartuli-lint` command, the build plugin and
`swift package kartuli-lint` all use this library and print the findings in Xcode's format.

მხოლოდ ქართულთან დაკავშირებული წესები: KartuliKit გრამატიკის ან ორთოგრაფიის ხელსაწყო არ არის.
placeholder-ების შეცდომა error-ია (აპი შეიძლება გაითიშოს), დანარჩენი გაფრთხილებაა. `kartuli-lint`
ბრძანება, build plugin და `swift package kartuli-lint` ამ ბიბლიოთეკას იყენებს და შედეგებს Xcode-ის
ფორმატში წერს.

```swift
import KartuliLint

let config = LintConfiguration(
    allow: ["iPhone", "Wi-Fi"],
    glossary: Glossary([GlossaryEntry(avoid: "ავარი*", use: "საგზაო შემთხვევა")])
)
let linter = KartuliLinter(configuration: config)
linter.check("ავარიის შემდეგ").map(\.message)            // ["„ავარიის“ → „საგზაო შემთხვევა“"]
linter.check("%@ ფაილი", source: "%d files").map(\.rule) // [.placeholders]
linter.check("Cancel", source: "Cancel").map(\.rule)     // [.untranslated]
```

### Rules / წესები

| Rule / წესი | Default / ნაგულისხმევი | Finds / პოულობს |
|---|---|---|
| ``LintRule/placeholders`` | error | `%@`, `%d`, `%1$@`, `{name}` differ from the source / წყაროსგან განსხვავდება |
| ``LintRule/untranslated`` | warning | missing, empty, or letters but no Georgian letter / აკლია, ცარიელია, ან ქართული ასო არ არის |
| ``LintRule/glossary`` | warning | a term to avoid: „დასეივება“ → „შენახვა“ / ასარიდებელი სიტყვა |
| ``LintRule/quotes`` | warning | `"…"` `“…”` `«…»` around Georgian, a quote without its pair / არაქართული ბრჭყალები |
| ``LintRule/mixedScript`` | warning | Latin or Cyrillic inside a Georgian word: `ქუთaისი` / ლათინური ან კირილიცა ქართულ სიტყვაში |
| ``LintRule/emDash`` | off | an em dash `—` in Georgian text / em dash ქართულ ტექსტში |

The glossary only warns and never rewrites: the right case form of the replacement depends on the sentence.
A pattern ending with `*` matches every word that starts with it (`ავარი*` finds „ავარიის“); without `*`
only the exact word matches.

გლოსარი მხოლოდ აფრთხილებს და არასდროს ასწორებს: ჩანაცვლების სწორი ფორმა წინადადებაზეა დამოკიდებული.
`*`-ით დასრულებული ნიმუში ყველა სიტყვას პოულობს, რომელიც მისით იწყება (`ავარი*` პოულობს „ავარიის“);
`*`-ის გარეშე მხოლოდ ზუსტ სიტყვას.

### Using it / გამოყენება

On the command line, in a build, or by hand in a package:

ბრძანების ხაზიდან, build-ში, ან ხელით პაკეტში:

```sh
swift run kartuli-lint Resources/ --builtin-glossary
swift package kartuli-lint
```

```swift
.target(name: "MyApp", plugins: [.plugin(name: "KartuliLintPlugin", package: "KartuliKit")])
```

```
Resources/ka.lproj/Localizable.strings:1: warning: [glossary] „დასეივება“ → „შენახვა“ (key: save)
Resources/ka.lproj/Localizable.strings:2: error: [placeholders] placeholders differ: source %d, Georgian %@ (key: count)
```

In Xcode add the plugin under *Build Phases → Run Build Tool Plug-ins*. Warnings show next to the file;
placeholder errors fail the build. The command exits with 0 (no errors), 1 (errors) or 2 (bad input).

Xcode-ში plugin დაამატე *Build Phases → Run Build Tool Plug-ins*-ში. გაფრთხილებები ფაილის გვერდით ჩანს;
placeholder-ის შეცდომა build-ს აჩერებს. ბრძანების გასვლის კოდია 0 (შეცდომა არ არის), 1 (არის) ან 2 (არასწორი შეყვანა).

### Configuration / კონფიგურაცია

Put `.kartuli-lint.json` in the package or target folder. Glossary files can be JSON or YAML.

`.kartuli-lint.json` მოათავსე პაკეტის ან target-ის საქაღალდეში. გლოსარის ფაილი JSON ან YAML შეიძლება იყოს.

```json
{
  "rules": { "glossary": "error", "em-dash": "warning" },
  "allow": ["iPhone", "Wi-Fi", "LashaSoft"],
  "builtinGlossary": true,
  "glossaryFiles": ["kartuli-glossary.yaml"],
  "glossary": [ { "avoid": "ავარი*", "use": "საგზაო შემთხვევა" } ]
}
```

```yaml
- avoid: "ავარი*"
  use: "საგზაო შემთხვევა"
- avoid: [დასეივებ*, სეივ*]
  use: შენახვა
```

## Topics

### Linting / შემოწმება

- ``KartuliLinter``
- ``LintDiagnostic``
- ``LintRule``
- ``LintSeverity``

### Configuration / კონფიგურაცია

- ``LintConfiguration``
- ``LintInputError``

### Glossary / გლოსარი

- ``Glossary``
- ``GlossaryEntry``

### Files / ფაილები

- ``LocalizedEntry``
