# ``KartuliTranslit``

Romanize Georgian with the National System (2002) and fix text typed on the wrong keyboard layout.

ქართულის რომანიზაცია ეროვნული სისტემით (2002) და არასწორ განლაგებაზე აკრეფილი ტექსტის გასწორება.

## Overview

The National System was adopted in 2002 and approved by Presidential Decree No. 109 (2011).
KartuliKit leaves out the ejective apostrophes by default, as on road signs and in URLs.
The output never contains a Georgian letter: archaic letters follow pronunciation.

ეროვნული სისტემა მიღებულია 2002 წელს და დამტკიცებულია პრეზიდენტის №109 ბრძანებულებით (2011).
KartuliKit ნაგულისხმევად მკვეთრების აპოსტროფებს არ წერს, როგორც საგზაო ნიშნებსა და URL-ებში.
შედეგში ქართული ასო არასდროს რჩება: არქაული ასოები გამოთქმით გადადის.

```swift
import KartuliTranslit

"ბაღდათი".kartuliRomanized()                          // "baghdati"
"ბაგრატის ტაძარი".kartuliRomanized()                  // "bagratis tadzari"
"წყალტუბო".kartuliRomanized()                         // "tsqaltubo"
"წყალტუბო".kartuliRomanized(.nationalWithApostrophes) // "ts'q'alt'ubo"
```

### Mtavruli and Khutsuri / მთავრული და ხუცური

Mkhedruli has no case, so the result is lowercase. Mtavruli marks whole words, so it becomes whole-word
uppercase Latin. Asomtavruli and Nuskhuri are read like Mkhedruli.

მხედრულს რეგისტრი არ აქვს, ამიტომ შედეგი lowercase-ია. მთავრული მთლიან სიტყვას გამოკვეთს, ამიტომ
მთლიანად uppercase ლათინური ხდება. ასომთავრული და ნუსხური მხედრულივით იკითხება.

```swift
"ᲑᲐᲦᲓᲐᲗᲘ".kartuliRomanized()   // "BAGHDATI"
"ႡႠႶႣႠႧႨ".kartuliRomanized()   // "baghdati"
```

### Wrong keyboard layout / არასწორი განლაგება

People often type Georgian with the English layout active, or the other way round.
``Swift/StringProtocol/kartuliKeyboardLayoutFixed(_:)`` re-types the text key by key on the standard
Georgian QWERTY layout (the same on macOS and iOS). Shift gives another letter on seven keys:
R ღ, W ჭ, T თ, S შ, J ჟ, Z ძ, C ჩ. This is not transliteration: `chemi` becomes `ცჰემი`.

ხშირად ქართულს ინგლისური განლაგებით კრეფენ, ან პირიქით. ``Swift/StringProtocol/kartuliKeyboardLayoutFixed(_:)``
ტექსტს კლავიშ-კლავიშ თავიდან აკრეფს სტანდარტულ ქართულ QWERTY განლაგებაზე (ერთნაირია macOS-ზე და iOS-ზე).
Shift შვიდ კლავიშზე სხვა ასოს იძლევა: R ღ, W ჭ, T თ, S შ, J ჟ, Z ძ, C ჩ. ეს ტრანსლიტერაცია არ არის:
`chemi` ხდება `ცჰემი`.

```swift
"baRdaTi".kartuliKeyboardLayoutFixed(.latinToGeorgian)   // "ბაღდათი"
"gamarjoba".kartuliKeyboardLayoutFixed(.latinToGeorgian) // "გამარჯობა"
"ჰელლო".kartuliKeyboardLayoutFixed(.georgianToLatin)     // "hello"
```

## Topics

### Romanization / რომანიზაცია

- ``Swift/StringProtocol/kartuliRomanized(_:)``
- ``KartuliRomanization``

### Keyboard layout / კლავიატურის განლაგება

- ``Swift/StringProtocol/kartuliKeyboardLayoutFixed(_:)``
- ``KartuliLayoutConversion``
