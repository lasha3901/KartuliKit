# ``KartuliTypography``

Georgian quotes „ასე“ and word count.

ქართული ბრჭყალები „ასე“ და სიტყვების თვლა.

## Overview

Georgian quotes are „ (U+201E) and “ (U+201C), nested quotes too. `"…"`, `“…”` and `«…»` around text
that contains Georgian become „…“; `'…'` and quotes around text with no Georgian stay as they are.
This is not a grammar tool: dashes, spacing and punctuation are left as they are.

ქართული ბრჭყალებია „ (U+201E) და “ (U+201C), ჩადგმულიც. `"…"`, `“…”` და `«…»` ქართული ტექსტის
გარშემო ხდება „…“; `'…'` და ბრჭყალები ტექსტის გარშემო, სადაც ქართული არ არის, უცვლელია.
ეს გრამატიკის ინსტრუმენტი არ არის: ტირე, ჰარები და პუნქტუაცია უცვლელია.

```swift
import KartuliTypography

"ფილმი \"ჯარისკაცის მამა\"".kartuliTypographyFixed()  // "ფილმი „ჯარისკაცის მამა“"
"ღილაკი \"Save\"".kartuliTypographyFixed()           // "ღილაკი \"Save\""
"iPhone-ის ეკრანი 6.1 დიუმია".kartuliWordCount        // 4
```

## Topics

### Issues / შეცდომები

- ``KartuliTypographyIssue``
- ``KartuliTypographyOptions``
