# ``KartuliLint``

Checks Georgian translations in `.xcstrings` and `.strings` files.

ამოწმებს ქართულ თარგმანებს `.xcstrings` და `.strings` ფაილებში.

## Overview

Only Georgian-specific rules: KartuliKit is not a grammar or spelling tool. Placeholder mistakes are errors
(they can crash the app); everything else is a warning. The `kartuli-lint` command prints the findings in
Xcode's format.

მხოლოდ ქართულთან დაკავშირებული წესები: KartuliKit გრამატიკის ან ორთოგრაფიის ხელსაწყო არ არის.
placeholder-ების შეცდომა error-ია (აპი შეიძლება გაითიშოს), დანარჩენი გაფრთხილებაა.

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

## Topics

### Linting / შემოწმება

- ``KartuliLinter``
- ``LintConfiguration``
- ``LintRule``
- ``LintSeverity``
- ``LintDiagnostic``

### Glossary / გლოსარი

- ``Glossary``
- ``GlossaryEntry``

### Files / ფაილები

- ``LocalizedEntry``
- ``StringCatalogReader``
- ``StringsFileReader``
- ``Placeholder``
- ``LintInputError``
