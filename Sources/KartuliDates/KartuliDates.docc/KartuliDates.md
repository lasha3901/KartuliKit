# ``KartuliDates``

Georgian dates: month and weekday forms, „2026 წლის 30 ნოემბერი“, relative time, durations.

ქართული თარიღები: თვეებისა და კვირის დღეების ფორმები, „2026 წლის 30 ნოემბერი“, ფარდობითი დრო, ხანგრძლივობა.

## Overview

Works the same on Apple platforms and Linux (Foundation on Linux has no `RelativeDateTimeFormatter`).
Time is 24-hour with a two-digit hour („09:05“).

ერთნაირად მუშაობს Apple-ის პლატფორმებსა და Linux-ზე. დრო 24-საათიანია, ორნიშნა საათით („09:05“).

```swift
import KartuliDates

KartuliMonth.november.name(.genitive)                  // "ნოემბრის"
KartuliWeekday.monday.name(.recurring)                 // "ორშაბათობით"
date.kartuliFormatted(includesTime: true)              // "2026 წლის 30 ნოემბერი, 14:30"
date.kartuliRelative(to: now)                          // "5 წუთის წინ", "გუშინ", "2 წელიწადში"
kartuliDuration(seconds: 3930)                         // "1 საათი, 5 წუთი და 30 წამი"
```

## Topics

### Names / სახელები

- ``KartuliMonth``
- ``KartuliWeekday``

### Formatting / ფორმატირება

- ``KartuliDateStyle``
- ``KartuliNumberStyle``
- ``KartuliDurationStyle``
- ``kartuliDuration(seconds:style:)``
