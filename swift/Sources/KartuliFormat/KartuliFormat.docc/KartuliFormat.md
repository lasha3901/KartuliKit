# ``KartuliFormat``

Prices „1 234.50 ₾“ and Georgian phone numbers „+995 555 12 34 56“.

ფასები „1 234.50 ₾“ და ქართული ტელეფონის ნომრები „+995 555 12 34 56“.

## Overview

Prices use a point before the tetri, a no-break space between thousands and the sign after the number for
every currency. Phone numbers accept what people type (with or without +995, spaces, dashes, brackets) and are
always written with spaces, never with dashes: other systems do not read dashed numbers as phone numbers.

ფასებში თეთრის წინ წერტილია, ათასებს შორის უწყვეტი ჰარი, ნიშანი კი რიცხვის შემდეგ ყველა ვალუტაში.
ტელეფონის ნომერი მიიღება ისე, როგორც აკრეფენ (+995-ით ან მის გარეშე, ჰარებით, ტირეებით, ფრჩხილებით), და
ყოველთვის ჰარებით იწერება, ტირეების გარეშე: სხვა სისტემები ტირეებიან ნომერს ტელეფონად ვერ ცნობენ.

```swift
import KartuliFormat
import KartuliNumbers

KartuliMoney(1984, 50, .lari).formatted()            // "1 984.50 ₾"
KartuliPhoneNumber("555-12-34-56")?.formatted()      // "+995 555 12 34 56"
```

### Prices / ფასები

Prices extend `KartuliMoney` from KartuliNumbers, which keeps whole minor units, so there is
no rounding. Whole amounts have no `.00` unless you ask for it. All spaces are U+00A0, so a price never
breaks across lines.

ფასები KartuliNumbers-ის `KartuliMoney`-ს აფართოებს, რომელიც მთელ წვრილ ერთეულებს ინახავს,
ამიტომ დამრგვალება არ ხდება. მთელ თანხას `.00` არ აქვს, თუ არ მოითხოვ. ყველა ჰარი U+00A0-ია, რომ ფასი
ორ ხაზზე არ გაიყოს.

```swift
KartuliMoney(5, 0, .lari).formatted()                        // "5 ₾"
KartuliMoney(5, 0, .lari).formatted(alwaysShowsMinor: true)  // "5.00 ₾"
KartuliMoney(5, 30, .euro).formatted()                       // "5.30 €"
KartuliMoney(-5, 30, .dollar).formatted()                    // "-5.30 $"
1984000.kartuliGrouped                                       // "1 984 000"
```

### Phone numbers / ტელეფონის ნომრები

Mobiles start with 5. Landline area codes start with 3 or 4: Tbilisi is 32, then the number is grouped
as „2 12 34 56“; other areas have three digits (422 Batumi). The local style writes landlines with 0.

მობილური 5-ით იწყება. სტაციონარულის კოდი 3-ით ან 4-ით იწყება: თბილისი 32-ია და ნომერი ასე იყოფა:
„2 12 34 56“; სხვა რეგიონებს სამნიშნა კოდი აქვს (422 ბათუმი). ადგილობრივი სტილი სტაციონარულს 0-ით წერს.

```swift
KartuliPhoneNumber("0322123456")?.formatted()         // "+995 32 2 12 34 56"
KartuliPhoneNumber("0322123456")?.formatted(.local)   // "032 2 12 34 56"
KartuliPhoneNumber("+995 422 27 12 34")?.formatted(.local)  // "0422 27 12 34"
KartuliPhoneNumber("555 12 34 56")?.e164              // "+995555123456"
KartuliPhoneNumber("555-12-34")                       // nil - too short / მოკლეა
```

## Topics

### Prices / ფასები

- ``KartuliNumbers/KartuliMoney/formatted(alwaysShowsMinor:)``
- ``KartuliNumbers/KartuliMoney/Currency/symbol``
- ``Swift/BinaryInteger/kartuliGrouped``

### Phone numbers / ტელეფონის ნომრები

- ``KartuliPhoneNumber``
