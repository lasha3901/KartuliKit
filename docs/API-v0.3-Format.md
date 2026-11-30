# KartuliFormat v0.3 - design / დიზაინი

Status: **decided and implemented** (F1-F5 answered 2026-11-30) / სტატუსი: **გადაწყვეტილია და დაწერილია**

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

Money(1234, 50, .lari).kartuliFormatted()          // "1 234.50 ₾"
Money(5, 0, .dollar).kartuliFormatted()            // "5 $"
KartuliPhoneNumber("555-12-34-56")?.formatted()    // "+995 555 12 34 56"
KartuliPhoneNumber("+995 32 2 12 34 56")?.kind     // .landline
KartuliPhoneNumber("555 12 34")                    // nil (too short)
```

`Money` comes from KartuliNumbers (lari, dollar, euro).

## Decisions / გადაწყვეტილებები (Lasha, 2026-11-30)

- **F1.** `1 234.50 ₾`: a point before the tetri (not Apple's comma), a no-break space between thousands.
- **F2.** The sign after the number for every currency (`5 $`, `5 €`); whole amounts `5 ₾`, option `5.00 ₾`.
- **F3.** Mobile `+995 555 12 34 56`, local `555 12 34 56`; never dashes (systems don't read them as numbers).
- **F4.** Landlines: Tbilisi `+995 32 2 12 34 56` / `032 2 12 34 56`; regions `+995 422 27 12 34` / `0422 27 12 34`.
- **F5.** Accept +995, 995, 00995, spaces, dashes, brackets, dots, landline 0; output never has dashes.
