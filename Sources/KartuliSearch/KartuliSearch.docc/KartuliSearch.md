# ``KartuliSearch``

Find Georgian text however the query is typed: Georgian, Mtavruli, Latin, the Georgian keyboard layout, with typos.

ქართული ტექსტის პოვნა, როგორც არ უნდა აიკრიფოს: ქართულად, მთავრულით, ლათინურით, ქართული განლაგებით, შეცდომებით.

## Overview

Text and query are compared as lowercase Latin keys (National romanization without apostrophes). Query
letters follow the Georgian keyboard layout, Shift included, and common habits: `x` = ხ, `g` = ღ, `dj` = ჯ,
`y` = ყ, `w` = წ or ჭ. Without a dictionary, aspirate and ejective pairs both match (თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ).

ტექსტი და მოთხოვნა lowercase ლათინური გასაღებებით დარდება. მოთხოვნის ასოები ქართულ განლაგებას მიჰყვება
(Shift-ითაც) და ჩვევებს: `x` = ხ, `g` = ღ, `dj` = ჯ, `y` = ყ, `w` = წ ან ჭ. ლექსიკონის გარეშე წყვილები
ორივე ემთხვევა (თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ).

Since v0.4 other forms of a noun match too (`matchesWordForms`, on by default), by the KartuliGrammar rules.
v0.4-დან სახელის სხვა ფორმებიც ემთხვევა (`matchesWordForms`, ნაგულისხმევად ჩართული), KartuliGrammar-ის წესებით.

```swift
import KartuliSearch

"თბილისი".kartuliMatches("tbil")          // true - prefix
"საქართველო".kartuliMatches("saqartvelo") // true - keyboard layout / განლაგება
"ხაჭაპური".kartuliMatches("xachapuri")    // true - informal / არაფორმალური
"თბილისი".kartuliMatches("tbilsii")       // true - one typo / ერთი შეცდომა
"თბილისი".kartuliMatches("თბილისში")      // true - another form / სხვა ფორმა (v0.4)

["ბათუმი", "თბილისი", "წყალტუბო"].kartuliSearch("wyaltubo") { $0 }  // ["წყალტუბო"]
```

## Topics

### Search / ძებნა

- ``KartuliSearch``
