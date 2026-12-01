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

"თბილისი".kartuliRomanized()                          // "tbilisi"
"წყალტუბო".kartuliRomanized()                         // "tsqaltubo"
"წყალტუბო".kartuliRomanized(.nationalWithApostrophes) // "ts'q'alt'ubo"
"ᲗᲑᲘᲚᲘᲡᲘ".kartuliRomanized()                          // "TBILISI"

"gamarjoba".kartuliKeyboardLayoutFixed(.latinToGeorgian)  // "გამარჯობა"
```

## Topics

### Romanization / რომანიზაცია

- ``KartuliRomanization``

### Keyboard layout / კლავიატურის განლაგება

- ``KartuliLayoutConversion``
