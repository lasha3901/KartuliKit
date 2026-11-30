# KartuliDates v0.3 - design / დიზაინი

Status: **draft, questions D1-D6 open** / სტატუსი: **დრაფტი, კითხვები D1-D6 ღიაა**

Goal: Georgian dates that read naturally: month and weekday names in the right case, relative time
("5 წუთის წინ"), durations. Works the same on Linux (Foundation on Linux has no `RelativeDateTimeFormatter`).
მიზანი: ქართული თარიღები ბუნებრივად: თვე და კვირის დღე სწორ ბრუნვაში, ფარდობითი დრო, ხანგრძლივობა.

## What Apple gives today / რას იძლევა Apple (`ka_GE`)

| style | output |
|---|---|
| short | `30.11.26` |
| medium | `30 ნოე. 2026` |
| long | `30 ნოემბერი, 2026` |
| full | `ორშაბათი, 30 ნოემბერი, 2026` |

Months: იანვარი … დეკემბერი; weekdays: კვირა, ორშაბათი … შაბათი. Only the nominative case.
მხოლოდ სახელობითი ბრუნვა.

## API sketch / API-ს მონახაზი

```swift
import KartuliDates

KartuliMonth.november.name(.nominative)      // "ნოემბერი"
KartuliMonth.november.name(.genitive)        // "ნოემბრის"  ❓ D2
KartuliMonth.november.name(.inside)          // "ნოემბერში" ❓ D2
KartuliWeekday.monday.name(.dative)          // "ორშაბათს"  ❓ D3

date.kartuliFormatted(.long)                 // ❓ D1
date.kartuliRelative(to: now)                // "5 წუთის წინ", "5 წუთში", "გუშინ" ❓ D4
Duration.seconds(7500).kartuliWords          // "2 საათი და 5 წუთი" ❓ D5
```

## Questions / კითხვები (one at a time / სათითაოდ)

- **D1.** The default long date: `30 ნოემბერი, 2026` (Apple) or `2026 წლის 30 ნოემბერი`?
- **D2.** Month case forms we need, and irregular stems (ნოემბერი → ნოემბრის).
- **D3.** Weekday forms: ორშაბათს, ორშაბათის, ორშაბათობით?
- **D4.** Relative time words: ახლახან, წუთის წინ, გუშინ, გუშინწინ, ხვალ, ზეგ; numbers as digits or words?
- **D5.** Durations: `2 საათი და 5 წუთი`, short form `2 სთ 5 წთ`?
- **D6.** Time: 24-hour only (`14:30`)?
