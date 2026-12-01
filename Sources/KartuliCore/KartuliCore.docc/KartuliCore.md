# ``KartuliCore``

Recognize Georgian scripts, find mixed-script words and normalize Georgian text.

ქართული დამწერლობების ამოცნობა, შერეული სიტყვების პოვნა და ტექსტის ნორმალიზაცია.

## Overview

Georgian is written in Mkhedruli today. Mtavruli is its "capital" form, used for whole words or
phrases (headings), never for a first letter only. Asomtavruli and Nuskhuri form the ecclesiastical
Khutsuri script. KartuliCore tells them apart from each other and from Latin and Cyrillic.

ქართული დღეს მხედრულით იწერება. მთავრული მისი „დიდი“ ფორმაა და მთლიან სიტყვას ან ფრაზას
გამოკვეთს (სათაურები), არასდროს მხოლოდ პირველ ასოს. ასომთავრული და ნუსხური ხუცურს ქმნის.
KartuliCore მათ ერთმანეთისგან, ლათინურისა და კირილიცასგან არჩევს.

```swift
import KartuliCore

"Hello გამარჯობა".kartuliScripts       // [.latin, .mkhedruli]
"თბილისი და ქუთaისი".kartuliMixedScriptWords  // ["ქუთaისი"] - Latin "a" / ლათინური "a"
"ᲗᲑᲘᲚᲘᲡᲘ".kartuliNormalized()          // "თბილისი"
```

## Topics

### Scripts / დამწერლობები

- ``KartuliScript``

### Normalization / ნორმალიზაცია

- ``KartuliNormalizationOptions``
