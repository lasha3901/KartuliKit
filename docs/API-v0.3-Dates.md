# KartuliDates v0.3 - design / დიზაინი

Status: **decided and implemented** (D1-D6 answered 2026-11-30) / სტატუსი: **გადაწყვეტილია და დაწერილია**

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
KartuliMonth.november.name(.genitive)        // "ნოემბრის"
KartuliMonth.november.name(.inside)          // "ნოემბერში"
KartuliWeekday.monday.name(.dative)          // "ორშაბათს"
KartuliWeekday.monday.name(.recurring)       // "ორშაბათობით"

date.kartuliFormatted()                      // "2026 წლის 30 ნოემბერი"
date.kartuliFormatted(.dayMonthYear)         // "30 ნოემბერი, 2026"
date.kartuliFormatted(includesTime: true)    // "2026 წლის 30 ნოემბერი, 14:30"
date.kartuliRelative(to: now)                // "5 წუთის წინ", "5 წუთში", "გუშინ", "2 წელიწადში"
kartuliDuration(seconds: 3930)               // "1 საათი, 5 წუთი და 30 წამი"
kartuliDuration(seconds: 3930, style: .short) // "1 სთ 5 წთ 30 წმ"
```

## Decisions / გადაწყვეტილებები (Lasha, 2026-11-30)

- **D1.** Default `2026 წლის 30 ნოემბერი`; option `30 ნოემბერი, 2026`.
- **D2.** Month forms: nominative, -ის, -ს, -ში, -მდე, -დან (table in `MonthsAndWeekdays.swift`; ნოემბრის but ნოემბერში).
- **D3.** Weekday forms: nominative, -ის, -ს, -ობით, -მდე, -დან; no -ში.
- **D4.** ახლახან / ახლავე, N წუთის წინ / N წუთში, … N წლის წინ / N წელიწადში; „1 საათის წინ“; digits by default, words as an option.
- **D5.** `1 საათი, 5 წუთი და 30 წამი`, zero parts left out; short `1 სთ 5 წთ 30 წმ`, days `2 დღე` / `2 დღ`.
- **D6.** 24-hour, two-digit hour `09:05`; date with time `2026 წლის 30 ნოემბერი, 14:30`; no AM/PM.

- Number words: past „ხუთი წუთის წინ“; future drops the final ი: „ორ წელიწადში“, „ხუთ წუთში“, „ათ წუთში“ (რვა, ცხრა unchanged).
