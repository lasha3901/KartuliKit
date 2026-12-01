# ``KartuliFormat``

Prices „1 234.50 ₾“ and Georgian phone numbers „+995 555 12 34 56“.

ფასები „1 234.50 ₾“ და ქართული ტელეფონის ნომრები „+995 555 12 34 56“.

## Overview

Prices use a point before the tetri, a no-break space between thousands and the sign after the number for
every currency. Phone numbers accept what people type (with or without +995, spaces, dashes, brackets) and are
always written with spaces, never with dashes.

ფასებში თეთრის წინ წერტილია, ათასებს შორის უწყვეტი ჰარი, ნიშანი კი რიცხვის შემდეგ. ტელეფონის ნომერი
მიიღება ისე, როგორც აკრეფენ, და ყოველთვის ჰარებით იწერება, ტირეების გარეშე.

```swift
import KartuliFormat
import KartuliNumbers

KartuliMoney(1234, 50, .lari).formatted()               // "1 234.50 ₾"
KartuliMoney(5, 0, .dollar).formatted()                 // "5 $"
KartuliPhoneNumber("555-12-34-56")?.formatted()          // "+995 555 12 34 56"
KartuliPhoneNumber("0322123456")?.formatted(.local)      // "032 2 12 34 56"
```

## Topics

### Prices / ფასები

- ``Swift/BinaryInteger/kartuliGrouped``

### Phone numbers / ტელეფონის ნომრები

- ``KartuliPhoneNumber``
