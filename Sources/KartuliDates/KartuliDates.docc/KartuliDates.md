# ``KartuliDates``

Georgian dates: month and weekday forms, „2026 წლის 30 ნოემბერი“, relative time, durations.

ქართული თარიღები: თვეებისა და კვირის დღეების ფორმები, „2026 წლის 30 ნოემბერი“, ფარდობითი დრო, ხანგრძლივობა.

## Overview

Works the same on Apple platforms and Linux (Foundation on Linux has no `RelativeDateTimeFormatter`).
Time is 24-hour with a two-digit hour („09:05“), never AM/PM. A noun after a number stays singular:
„5 წუთის წინ“, „2 საათი“.

ერთნაირად მუშაობს Apple-ის პლატფორმებსა და Linux-ზე (Linux-ის Foundation-ს `RelativeDateTimeFormatter` არ აქვს).
დრო 24-საათიანია, ორნიშნა საათით („09:05“), AM/PM-ის გარეშე. რიცხვის შემდეგ სახელი მხოლობითშია:
„5 წუთის წინ“, „2 საათი“.

```swift
import KartuliDates

date.kartuliFormatted()                      // "1984 წლის 30 ნოემბერი"
date.kartuliFormatted(includesTime: true)    // "1984 წლის 30 ნოემბერი, 14:30"
date.kartuliRelative(to: now)                // "5 წუთის წინ", "გუშინ", "2 წელიწადში"
kartuliDuration(seconds: 3930)               // "1 საათი, 5 წუთი და 30 წამი"
```

### Month and weekday names / თვეები და კვირის დღეები

Names come in the forms an app needs. Stems that lose a vowel (ნოემბერი → ნოემბრის) are listed, never
guessed. Weekdays have no -ში form; -ობით means "every": ორშაბათობით.

სახელები იმ ფორმებშია, რაც აპს სჭირდება. ფუძეები, რომლებიც ხმოვანს კარგავს (ნოემბერი → ნოემბრის),
ჩამოწერილია და არა გამოცნობილი. კვირის დღეებს -ში ფორმა არ აქვს; -ობით ნიშნავს „ყოველ“: ორშაბათობით.

```swift
KartuliMonth.november.name()            // "ნოემბერი"
KartuliMonth.november.name(.genitive)   // "ნოემბრის"
KartuliMonth.november.name(.inside)     // "ნოემბერში"
KartuliMonth.november.name(.until)      // "ნოემბრამდე"
KartuliWeekday.sunday.name(.from)       // "კვირიდან"
KartuliWeekday.monday.name(.recurring)  // "ორშაბათობით"
```

### Dates and times / თარიღი და დრო

The long style „1984 წლის 30 ნოემბერი“ is the default, as in official texts; „30 ნოემბერი, 1984“ is the
``KartuliDateStyle/dayMonthYear`` option. Pass a `timeZone` when the date must not follow the device.

გრძელი სტილი „1984 წლის 30 ნოემბერი“ ნაგულისხმევია, როგორც ოფიციალურ ტექსტებში; „30 ნოემბერი, 1984“ -
``KartuliDateStyle/dayMonthYear`` ვარიანტი. გადაეცი `timeZone`, როცა თარიღი მოწყობილობას არ უნდა მიჰყვეს.

```swift
date.kartuliFormatted(.dayMonthYear)    // "30 ნოემბერი, 1984"
date.kartuliTime()                      // "14:30"
date.kartuliMonth().name(.inside)       // "ნოემბერში"
date.kartuliWeekday().name()            // "პარასკევი"
```

### Relative time / ფარდობითი დრო

| | past / წარსული | future / მომავალი |
|---|---|---|
| < 1 min | ახლახან | ახლავე |
| minutes | 5 წუთის წინ | 5 წუთში |
| hours | 1 საათის წინ | 2 საათში |
| 1 day | გუშინ | ხვალ |
| 2 days | გუშინწინ | ზეგ |
| days | 3 დღის წინ | 3 დღეში |
| weeks | 2 კვირის წინ | 2 კვირაში |
| months | 2 თვის წინ | 2 თვეში |
| years | 2 წლის წინ | 2 წელიწადში |

Numbers are digits by default. With words, a future number drops its final ი: „ორ წელიწადში“.

რიცხვები ნაგულისხმევად ციფრებით იწერება. სიტყვებით მომავალში რიცხვს ბოლო ი ეკვეცება: „ორ წელიწადში“.

```swift
fiveMinutesAgo.kartuliRelative(numbers: .words)  // "ხუთი წუთის წინ"
inTwoYears.kartuliRelative(numbers: .words)      // "ორ წელიწადში"
```

### Durations / ხანგრძლივობა

Zero parts are left out. The short style is for narrow places.

ნულოვანი ნაწილები გამოტოვებულია. მოკლე სტილი ვიწრო ადგილისთვისაა.

```swift
kartuliDuration(seconds: 7200)                 // "2 საათი"
kartuliDuration(seconds: 3930, style: .short)  // "1 სთ 5 წთ 30 წმ"
```

## Topics

### Names / სახელები

- ``KartuliMonth``
- ``KartuliWeekday``

### Dates and times / თარიღი და დრო

- ``Foundation/Date/kartuliFormatted(_:includesTime:timeZone:)``
- ``KartuliDateStyle``
- ``Foundation/Date/kartuliTime(timeZone:)``
- ``Foundation/Date/kartuliMonth(timeZone:)``
- ``Foundation/Date/kartuliWeekday(timeZone:)``

### Relative time / ფარდობითი დრო

- ``Foundation/Date/kartuliRelative(to:numbers:timeZone:)``

### Durations / ხანგრძლივობა

- ``kartuliDuration(seconds:style:)``
- ``KartuliDurationStyle``
