# ``KartuliNumbers``

Write numbers, ordinals and money in Georgian words, and use old alphabetic numerals.

რიცხვები, რიგობითი რიცხვები და თანხა ქართული სიტყვებით; ძველი ანბანური რიცხვები.

## Overview

Georgian counts in twenties below 100: 21 is ოც-და-ერთი (20 + 1), 99 is ოთხმოც-და-ცხრამეტი
(4 × 20 + 19). A noun after a number stays singular: ხუთი ლარი.

ქართული 100-მდე ოცობით ითვლის: 21 არის ოც-და-ერთი (20 + 1), 99 - ოთხმოც-და-ცხრამეტი
(4 × 20 + 19). რიცხვის შემდეგ არსებითი სახელი მხოლობითშია: ხუთი ლარი.

```swift
import KartuliNumbers

1985.kartuliWords                   // "ათას ცხრაას ოთხმოცდახუთი"
21.kartuliOrdinalWords              // "ოცდამეერთე"
21.kartuliOrdinalShort              // "21-ე"
KartuliMoney(5, 30, .lari).words()  // "ხუთი ლარი და ოცდაათი თეთრი"
2026.georgianAlphabeticNumeral()    // "ცკვ"
```

## Topics

### Money / ფული

- ``KartuliMoney``

### Alphabetic numerals / ანბანური რიცხვები

- ``KartuliAlphabeticNumeralScript``

### Number style / რიცხვის სტილი

- ``KartuliNumberStyle``

### Limits / ზღვრები

- ``kartuliWordsRange``
