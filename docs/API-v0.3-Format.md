# KartuliFormat v0.3 - design / დიზაინი

Status: **draft, questions F1-F5 open** / სტატუსი: **დრაფტი, კითხვები F1-F5 ღიაა**

Goal: Georgian phone numbers (+995) and prices in lari (₾), the same on Apple platforms and Linux.
მიზანი: ქართული ტელეფონის ნომრები (+995) და ფასები ლარში (₾), ერთნაირად Apple-სა და Linux-ზე.

## What Apple / ICU gives today (`ka_GE`) / რას იძლევა Apple

| value | output |
|---|---|
| 1234.5 GEL | `1 234,50 ₾` (no-break spaces) |
| 5 GEL | `5,00 ₾` |
| 1234567.89 | `1 234 567,89` |

## API sketch / API-ს მონახაზი

```swift
import KartuliFormat

Money(1234, 50, .lari).kartuliFormatted()          // "1 234,50 ₾"  ❓ F1, F2
KartuliPhoneNumber("555123456")?.formatted()       // "+995 555 12 34 56"  ❓ F3
KartuliPhoneNumber("+995 32 2 12 34 56")?.kind     // .landline  ❓ F4
KartuliPhoneNumber("555 12 34")                    // nil (too short)  ❓ F5
```

`Money` comes from KartuliNumbers (lari, dollar, euro).

## Questions / კითხვები (one at a time / სათითაოდ)

- **F1.** Price format: `1 234,50 ₾` (Apple), or another (`1234.50 ₾`, `₾1,234.50`, `1 234.50 ლარი`)?
- **F2.** Whole lari: `5 ₾` or `5,00 ₾`? Dollar and euro: `$5`, `5 $`, `€5`?
- **F3.** Mobile numbers: `+995 555 12 34 56`, local `555 12 34 56`?
- **F4.** Landlines (Tbilisi 32, regions): grouping?
- **F5.** Which input to accept: with/without +995, 00995, spaces, dashes, brackets?
