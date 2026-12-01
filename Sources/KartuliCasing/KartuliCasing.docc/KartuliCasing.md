# ``KartuliCasing``

Uppercase text and choose what happens to Georgian: Mtavruli or unchanged Mkhedruli.

uppercase და არჩევანი ქართულისთვის: მთავრული ან უცვლელი მხედრული.

## Overview

Since Unicode 11, `"შენახვა".uppercased()` returns `"ᲨᲔᲜᲐᲮᲕᲐ"`. Mtavruli emphasizes whole words or
phrases (headings), so ``Swift/StringProtocol/kartuliUppercased(georgian:)`` uppercases Georgian to
Mtavruli by default: when Latin is uppercased, Georgian is too. Use `.preserve` when a font has no Mtavruli
or the UI (buttons, List section headers) uppercases labels you did not mean to emphasize.

Unicode 11-დან `"შენახვა".uppercased()` აბრუნებს `"ᲨᲔᲜᲐᲮᲕᲐ"`-ს. მთავრული მთლიან სიტყვას ან ფრაზას
გამოკვეთს (სათაურები), ამიტომ `kartuliUppercased(georgian:)` ნაგულისხმევად მთავრულს იძლევა: როცა
ლათინური uppercase-ში გადადის, ქართულიც გადადის. `.preserve` გამოიყენე, როცა შრიფტს მთავრული არ აქვს
ან UI (ღილაკები, List-ის სექციის სათაურები) ისეთ წარწერებს ადიდებს, რომელთა გამოკვეთაც არ გინდოდა.

```swift
import KartuliCasing

"Save შენახვა".kartuliUppercased()                     // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
"Save შენახვა".kartuliUppercased(georgian: .preserve)  // "SAVE შენახვა"
"ბაგრატის ტაძარი".kartuliUppercased()                  // "ᲑᲐᲒᲠᲐᲢᲘᲡ ᲢᲐᲫᲐᲠᲘ"
"ᲑᲐᲦᲓᲐᲗᲘ".containsMtavruli                             // true
```

Mtavruli is never a "first capital letter": there is no Georgian `capitalized()`. Asomtavruli and Nuskhuri
(Khutsuri) keep their standard Unicode casing in both modes (ⴁ ↔ Ⴁ).

მთავრული არასდროს არის „პირველი დიდი ასო“: ქართული `capitalized()` არ არსებობს. ასომთავრული და
ნუსხური (ხუცური) ორივე რეჟიმში Unicode-ის სტანდარტულ რეგისტრს იცავს (ⴁ ↔ Ⴁ).

### SwiftUI views / SwiftUI view-ები

SwiftUI's `.textCase(.uppercase)` turns Georgian in `Text` into Mtavruli. ``KartuliText`` reads the same
environment value and applies the same rule, so `.kartuliUppercasing(.preserve)` can keep Mkhedruli.
SwiftUI is available on Apple platforms only.

SwiftUI-ის `.textCase(.uppercase)` `Text`-ში ქართულს მთავრულად აქცევს. ``KartuliText`` იმავე
environment-ს კითხულობს და იმავე წესს იყენებს, ამიტომ `.kartuliUppercasing(.preserve)` მხედრულს
დატოვებს. SwiftUI მხოლოდ Apple-ის პლატფორმებზეა.

```swift
KartuliText("შენახვა Save")
    .textCase(.uppercase)
    .kartuliUppercasing(.preserve)   // "შენახვა SAVE"
```

## Topics

### Uppercasing / uppercase

- ``Swift/StringProtocol/kartuliUppercased(georgian:)``
- ``KartuliUppercasing``
- ``Swift/StringProtocol/containsMtavruli``

### SwiftUI views / SwiftUI view-ები

- ``KartuliText``
- ``SwiftUICore/View/kartuliUppercasing(_:)``
- ``SwiftUICore/EnvironmentValues/kartuliUppercasing``
