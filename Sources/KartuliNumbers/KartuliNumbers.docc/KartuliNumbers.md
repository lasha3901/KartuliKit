# ``KartuliNumbers``

Write numbers, ordinals and money in Georgian words, and use old alphabetic numerals.

რიცხვები, რიგობითი რიცხვები და თანხა ქართული სიტყვებით; ძველი ანბანური რიცხვები.

## Overview

Georgian counts in twenties below 100: 21 is ოც-და-ერთი (20 + 1), 99 is ოთხმოც-და-ცხრამეტი
(4 × 20 + 19). Before a following number the final ი is dropped: ასი, but ას ერთი. A noun after a number
stays singular: ხუთი ლარი.

ქართული 100-მდე ოცობით ითვლის: 21 არის ოც-და-ერთი (20 + 1), 99 - ოთხმოც-და-ცხრამეტი
(4 × 20 + 19). მომდევნო რიცხვის წინ ბოლო ი იკვეცება: ასი, მაგრამ ას ერთი. რიცხვის შემდეგ
არსებითი სახელი მხოლობითშია: ხუთი ლარი.

```swift
import KartuliNumbers

1984.kartuliWords                   // "ათას ცხრაას ოთხმოცდაოთხი"
1984.kartuliOrdinalWords            // "ათას ცხრაას ოთხმოცდამეოთხე"
KartuliMoney(5, 30, .lari).words()  // "ხუთი ლარი და ოცდაათი თეთრი"
1984.kartuliAlphabeticNumeral()     // "ჩშპდ"
```

### Cardinal numbers / რაოდენობითი რიცხვები

``Swift/BinaryInteger/kartuliWords`` works for the whole ``kartuliWordsRange``, up to
999 999 999 999 999, and returns `nil` outside it.

``Swift/BinaryInteger/kartuliWords`` მუშაობს მთელ ``kartuliWordsRange``-ზე, 999 999 999 999 999-მდე,
და მის გარეთ `nil`-ს აბრუნებს.

```swift
0.kartuliWords        // "ნული"
21.kartuliWords       // "ოცდაერთი"
101.kartuliWords      // "ას ერთი"
2000.kartuliWords     // "ორი ათასი"
(-5).kartuliWords     // "მინუს ხუთი"
```

### Ordinals / რიგობითი რიცხვები

Only the last word changes. The short written form is `1-ლი`, `მე-N` when the word starts with მე-,
and `N-ე` otherwise.

იცვლება მხოლოდ ბოლო სიტყვა. მოკლე ფორმაა `1-ლი`, `მე-N`, თუ სიტყვა მე-თი იწყება, და `N-ე` სხვა შემთხვევაში.

```swift
1.kartuliOrdinalWords     // "პირველი"
21.kartuliOrdinalWords    // "ოცდამეერთე"
2000.kartuliOrdinalWords  // "მეორიათასე"
1.kartuliOrdinalShort     // "1-ლი"
2.kartuliOrdinalShort     // "მე-2"
21.kartuliOrdinalShort    // "21-ე"
```

### Money / ფული

``KartuliMoney`` keeps whole minor units (tetri, cents), so there is no rounding. A zero part is left out
by default. For prices with a currency sign („1 234.50 ₾“) import KartuliFormat.

``KartuliMoney`` მთელ წვრილ ერთეულებს (თეთრი, ცენტი) ინახავს, ამიტომ დამრგვალება არ ხდება.
ნულოვანი ნაწილი ნაგულისხმევად გამოტოვებულია. ფასისთვის ვალუტის ნიშნით („1 234.50 ₾“) გამოიყენე KartuliFormat.

```swift
KartuliMoney(5, 0, .lari).words()                        // "ხუთი ლარი"
KartuliMoney(0, 30, .lari).words()                       // "ოცდაათი თეთრი"
KartuliMoney(5, 0, .lari).words(includeZeroMinor: true)  // "ხუთი ლარი და ნული თეთრი"
KartuliMoney(1984, 0, .dollar).words()                   // "ათას ცხრაას ოთხმოცდაოთხი დოლარი"
```

### Alphabetic numerals / ანბანური რიცხვები

In old Georgian numerals each letter has a value and the values are added: 2026 = ც (2000) + კ (20) + ვ (6).
They work for 1...10 000, in Mkhedruli or Asomtavruli.

ძველ ქართულ რიცხვებში თითოეულ ასოს მნიშვნელობა აქვს და მნიშვნელობები იკრიბება: 2026 = ც (2000) + კ (20) + ვ (6).
მუშაობს 1...10 000-ისთვის, მხედრულით ან ასომთავრულით.

```swift
2026.kartuliAlphabeticNumeral()              // "ცკვ"
2026.kartuliAlphabeticNumeral(.asomtavruli)  // "ႺႩႥ"
```

## Topics

### Numbers in words / რიცხვები სიტყვებით

- ``Swift/BinaryInteger/kartuliWords``
- ``kartuliWordsRange``

### Ordinals / რიგობითი რიცხვები

- ``Swift/BinaryInteger/kartuliOrdinalWords``
- ``Swift/BinaryInteger/kartuliOrdinalShort``

### Money / ფული

- ``KartuliMoney``

### Alphabetic numerals / ანბანური რიცხვები

- ``Swift/BinaryInteger/kartuliAlphabeticNumeral(_:)``
- ``KartuliAlphabeticNumeralScript``

### Number style / რიცხვის სტილი

- ``KartuliNumberStyle``
