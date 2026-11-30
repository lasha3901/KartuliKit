# ``KartuliCasing``

Uppercase text and choose what happens to Georgian: Mtavruli or unchanged Mkhedruli.

uppercase და არჩევანი ქართულისთვის: მთავრული ან უცვლელი მხედრული.

## Overview

Since Unicode 11, `"შენახვა".uppercased()` returns `"ᲨᲔᲜᲐᲮᲕᲐ"`. Mtavruli emphasizes whole words or
phrases (headings), so ``Swift/StringProtocol/kartuliUppercased(georgian:)`` uppercases Georgian to
Mtavruli by default. Use `.preserve` when a font has no Mtavruli or the UI (buttons, List section
headers) uppercases labels on its own.

Unicode 11-დან `"შენახვა".uppercased()` აბრუნებს `"ᲨᲔᲜᲐᲮᲕᲐ"`-ს. მთავრული მთლიან სიტყვას ან ფრაზას
გამოკვეთს (სათაურები), ამიტომ `kartuliUppercased(georgian:)` ნაგულისხმევად მთავრულს იძლევა.
`.preserve` გამოიყენე, როცა შრიფტს მთავრული არ აქვს ან UI წარწერებს თავად ადიდებს.

```swift
import KartuliCasing

"Save შენახვა".kartuliUppercased()                     // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
"Save შენახვა".kartuliUppercased(georgian: .preserve)  // "SAVE შენახვა"
```

### SwiftUI

``KartuliText`` reads the environment `textCase` and applies the same rule.
``KartuliText`` environment-ის `textCase`-ს კითხულობს და იმავე წესს იყენებს.

```swift
KartuliText("შენახვა Save")
    .textCase(.uppercase)
    .georgianUppercasing(.preserve)   // "შენახვა SAVE"
```

## Topics

### Casing / რეგისტრი

- ``GeorgianUppercasing``

### SwiftUI

- ``KartuliText``
