# ``KartuliCore``

Recognize Georgian scripts, find mixed-script words, convert between scripts and normalize Georgian text.

ქართული დამწერლობების ამოცნობა, შერეული სიტყვების პოვნა, დამწერლობებს შორის გადაყვანა და ტექსტის ნორმალიზაცია.

## Overview

Georgian is written in Mkhedruli today. Mtavruli is its "capital" form, used for whole words or
phrases (headings), never for a first letter only. Asomtavruli and Nuskhuri form the ecclesiastical
Khutsuri script. KartuliCore tells them apart from each other and from Latin and Cyrillic.
The other KartuliKit modules build on it.

ქართული დღეს მხედრულით იწერება. მთავრული მისი „დიდი“ ფორმაა და მთლიან სიტყვას ან ფრაზას
გამოკვეთს (სათაურები), არასდროს მხოლოდ პირველ ასოს. ასომთავრული და ნუსხური ხუცურს ქმნის.
KartuliCore მათ ერთმანეთისგან, ლათინურისა და კირილიცასგან არჩევს. KartuliKit-ის სხვა მოდულები
მასზეა აგებული.

```swift
import KartuliCore

"Hello გამარჯობა".kartuliScripts             // [.latin, .mkhedruli]
"ბაღდათი და ქუთaისი".kartuliMixedScriptWords  // ["ქუთaისი"] - Latin "a" / ლათინური "a"
"ᲑᲐᲦᲓᲐᲗᲘ".kartuliNormalized()                 // "ბაღდათი"
```

### Scripts / დამწერლობები

Ask a character, a scalar or a whole string which scripts it uses. Digits, spaces and punctuation have
no script.

ჰკითხე სიმბოლოს, scalar-ს ან მთლიან სტრიქონს, რომელ დამწერლობას იყენებს. ციფრებს, ჰარს და
პუნქტუაციას დამწერლობა არ აქვს.

```swift
Character("ბ").kartuliScript                   // .mkhedruli
Character("Ⴁ").kartuliScript                   // .asomtavruli
Character("ბ").isGeorgianLetter                // true
"ბაგრატის ტაძარი, 1003".containsGeorgian     // true
"ბაგრატის ტაძარი, Bagrati".dominantKartuliScript  // .mkhedruli
```

### Mixed scripts / შერეული დამწერლობები

A Latin `a` or `o` inside a Georgian word looks right but breaks search and sorting.
``Swift/StringProtocol/kartuliMixedScriptWords`` finds such words; `kartuli-lint` reports them in translations.

ლათინური `a` ან `o` ქართულ სიტყვაში სწორად ჩანს, მაგრამ ძებნასა და დალაგებას აფუჭებს.
``Swift/StringProtocol/kartuliMixedScriptWords`` ასეთ სიტყვებს პოულობს; `kartuli-lint` თარგმანებში აჩვენებს.

### Converting and normalizing / გადაყვანა და ნორმალიზაცია

All four Georgian scripts have the same letter order in Unicode, so a letter converts by its position.
Normalize text before you compare, store or search it.

ოთხივე ქართულ დამწერლობას Unicode-ში ასოების ერთი რიგი აქვს, ამიტომ ასო თავისი ადგილით გადადის.
ტექსტის შედარებამდე, შენახვამდე ან ძებნამდე გამოიყენე ნორმალიზაცია.

```swift
"ბაღდათი".kartuliConverted(to: .mtavruli)       // "ᲑᲐᲦᲓᲐᲗᲘ"
"ბაღდათი".kartuliConverted(to: .asomtavruli)    // "ႡႠႶႣႠႧႨ"
"ႡႠႶႣႠႧႨ".kartuliNormalized([.khutsuriToMkhedruli])  // "ბაღდათი"
"  ბაღდათი   1984 ".kartuliNormalized([.collapseWhitespace])  // "ბაღდათი 1984"
```

## Topics

### Scripts / დამწერლობები

- ``KartuliScript``
- ``Swift/Character/kartuliScript``
- ``Swift/Character/isGeorgianLetter``
- ``Swift/Unicode/Scalar/kartuliScript``

### Text analysis / ტექსტის ანალიზი

- ``Swift/StringProtocol/kartuliScripts``
- ``Swift/StringProtocol/dominantKartuliScript``
- ``Swift/StringProtocol/containsGeorgian``
- ``Swift/StringProtocol/kartuliMixedScriptWords``

### Conversion / გადაყვანა

- ``Swift/StringProtocol/kartuliConverted(to:)``

### Normalization / ნორმალიზაცია

- ``Swift/StringProtocol/kartuliNormalized(_:)``
- ``KartuliNormalizationOptions``
