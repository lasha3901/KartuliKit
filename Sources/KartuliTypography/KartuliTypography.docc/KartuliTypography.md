# ``KartuliTypography``

Georgian quotes „ასე“, hyphen instead of em dash, and word count.

ქართული ბრჭყალები „ასე“, დეფისი em dash-ის ნაცვლად და სიტყვების თვლა.

## Overview

Georgian quotes are „ (U+201E) and “ (U+201C), nested quotes too. `"…"`, `“…”` and `«…»` around text
that contains Georgian become „…“; `'…'` and quotes around text with no Georgian stay as they are.
Georgian text uses a hyphen `-`, not an em dash `—`. This is not a grammar tool: spacing is not changed.

ქართული ბრჭყალებია „ (U+201E) და “ (U+201C), ჩადგმულიც. `"…"`, `“…”` და `«…»` ქართული ტექსტის
გარშემო ხდება „…“; `'…'` და ბრჭყალები ტექსტის გარშემო, სადაც ქართული არ არის, უცვლელია.
ქართულში იწერება დეფისი `-` და არა em dash `—`. ეს გრამატიკის ინსტრუმენტი არ არის: ჰარებს არ ვცვლით.

```swift
import KartuliTypography

"ფილმი \"ჯარისკაცის მამა\"".kartuliTypographyFixed()  // "ფილმი „ჯარისკაცის მამა“"
"ღილაკი \"Save\"".kartuliTypographyFixed()           // "ღილაკი \"Save\""
"თბილისი — დედაქალაქი".kartuliTypographyFixed()      // "თბილისი - დედაქალაქი"
"iPhone-ის ეკრანი 6.1 დიუმია".kartuliWordCount        // 4
```

## Topics

### Issues / შეცდომები

- ``TypographyIssue``
- ``TypographyOptions``
