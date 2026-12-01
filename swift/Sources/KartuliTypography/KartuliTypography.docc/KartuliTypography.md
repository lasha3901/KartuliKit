# ``KartuliTypography``

Georgian quotes „ასე“, quote checks and word count.

ქართული ბრჭყალები „ასე“, ბრჭყალების შემოწმება და სიტყვების თვლა.

## Overview

Georgian quotes are „ (U+201E) and “ (U+201C), nested quotes too. `"…"`, `“…”` and `«…»` around text
that contains Georgian become „…“; `'…'` and quotes around text with no Georgian stay as they are.
This is not a grammar tool: dashes, spacing and punctuation are left as they are, and an em dash in the
original text stays.

ქართული ბრჭყალებია „ (U+201E) და “ (U+201C), ჩადგმულიც. `"…"`, `“…”` და `«…»` ქართული ტექსტის
გარშემო ხდება „…“; `'…'` და ბრჭყალები ტექსტის გარშემო, სადაც ქართული არ არის, უცვლელია.
ეს გრამატიკის ინსტრუმენტი არ არის: ტირე, ჰარები და პუნქტუაცია უცვლელია, ორიგინალის em dash-იც რჩება.

```swift
import KartuliTypography

"ფილმი \"ჯარისკაცის მამა\"".kartuliTypographyFixed()  // "ფილმი „ჯარისკაცის მამა“"
"«ბაგრატის ტაძარი»".kartuliTypographyFixed()          // "„ბაგრატის ტაძარი“"
"ღილაკი \"Save\"".kartuliTypographyFixed()           // "ღილაკი \"Save\"" - no Georgian inside / შიგნით ქართული არ არის
"ბაღდათი".kartuliQuoted()                             // "„ბაღდათი“"
```

### Finding issues / შეცდომების პოვნა

``Swift/StringProtocol/kartuliTypographyIssues`` lists what is wrong and where, with a suggestion when there
is an automatic fix. `kartuli-lint` uses it for the `quotes` rule.

``Swift/StringProtocol/kartuliTypographyIssues`` აჩვენებს, რა არის არასწორი და სად, შემოთავაზებით, როცა
ავტომატური გასწორება არსებობს. `kartuli-lint` მას `quotes` წესისთვის იყენებს.

```swift
"ფილმი \"მამა\"".kartuliTypographyIssues.map(\.kind)  // [.nonGeorgianQuotes, .nonGeorgianQuotes]
"ფილმი „მამა".kartuliTypographyIssues.map(\.kind)    // [.unbalancedQuote]
```

### Word count / სიტყვების თვლა

Words are counted as in English: whitespace separates words, a hyphen does not split a word, and a number
in digits is one word.

სიტყვები ითვლება როგორც ინგლისურში: სიტყვებს ჰარი ყოფს, დეფისი სიტყვას არ ყოფს, ციფრებით დაწერილი
რიცხვი ერთი სიტყვაა.

```swift
"ბაგრატის ტაძარი აშენდა 1003 წელს".kartuliWordCount  // 5
"iPhone-ის ეკრანი 6.1 დიუმია".kartuliWordCount       // 4
```

## Topics

### Quotes / ბრჭყალები

- ``Swift/StringProtocol/kartuliTypographyFixed(_:)``
- ``KartuliTypographyOptions``
- ``Swift/StringProtocol/kartuliQuoted()``

### Issues / შეცდომები

- ``Swift/StringProtocol/kartuliTypographyIssues``
- ``KartuliTypographyIssue``

### Word count / სიტყვების თვლა

- ``Swift/StringProtocol/kartuliWordCount``
