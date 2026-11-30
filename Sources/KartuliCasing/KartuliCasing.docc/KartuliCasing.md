# ``KartuliCasing``

Uppercase text without turning Georgian into Mtavruli.

uppercase ისე, რომ ქართული მთავრულად არ გადაიქცეს.

## Overview

Since Unicode 11, `"შენახვა".uppercased()` returns `"ᲨᲔᲜᲐᲮᲕᲐ"`. Everyday Georgian has no letter
case, many fonts lack Mtavruli, and UI that uppercases labels (buttons, List section headers)
changes Georgian text. ``Swift/StringProtocol/kartuliUppercased(georgian:)`` keeps Mkhedruli by default.

Unicode 11-დან `"შენახვა".uppercased()` აბრუნებს `"ᲨᲔᲜᲐᲮᲕᲐ"`-ს. ყოველდღიურ ქართულში რეგისტრი
არ არის, ბევრ შრიფტს მთავრული არ აქვს, და UI, რომელიც წარწერებს uppercase-ით აჩვენებს, ქართულ
ტექსტს ცვლის. `kartuliUppercased(georgian:)` მხედრულს ნაგულისხმევად უცვლელად ტოვებს.

```swift
import KartuliCasing

"Save შენახვა".kartuliUppercased()                     // "SAVE შენახვა"
"Save შენახვა".kartuliUppercased(georgian: .mtavruli)  // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
```

### SwiftUI

``KartuliText`` reads the environment `textCase` and applies the same rule.
``KartuliText`` environment-ის `textCase`-ს კითხულობს და იმავე წესს იყენებს.

```swift
KartuliText("შენახვა Save")
    .textCase(.uppercase)   // "შენახვა SAVE"
```

## Topics

### Casing / რეგისტრი

- ``GeorgianUppercasing``

### SwiftUI

- ``KartuliText``
