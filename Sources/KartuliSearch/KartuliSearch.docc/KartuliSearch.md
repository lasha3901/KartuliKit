# ``KartuliSearch``

Find Georgian text however the query is typed: Georgian, Mtavruli, Latin, the Georgian keyboard layout, with typos.

ქართული ტექსტის პოვნა, როგორც არ უნდა აიკრიფოს: ქართულად, მთავრულით, ლათინურით, ქართული განლაგებით, შეცდომებით.

## Overview

People search for „ბაღდათი“ by typing `baghdati`, `bagdati`, `baRdaTi`, `ბაღდ` or `ბაღდათში`.
KartuliSearch finds the text in all these cases, without a dictionary and without Foundation.

„ბაღდათს“ ეძებენ ასე: `baghdati`, `bagdati`, `baRdaTi`, `ბაღდ` ან `ბაღდათში`. KartuliSearch ტექსტს
ყველა შემთხვევაში პოულობს, ლექსიკონისა და Foundation-ის გარეშე.

```swift
import KartuliSearch

"ბაღდათი".kartuliMatches("baghdati")   // true - romanization / რომანიზაცია
"ბაღდათი".kartuliMatches("baRdaTi")    // true - keyboard layout / განლაგება
"ბაღდათი".kartuliMatches("ბაღდ")       // true - prefix
"ბაღდათი".kartuliMatches("bagdadi")    // true - one typo / ერთი შეცდომა
"ბაღდათი".kartuliMatches("ბაღდათში")   // true - another form / სხვა ფორმა

let places = ["ბაღდათი", "ბაგრატის ტაძარი", "გელათის მონასტერი", "წყალტუბო"]
places.kartuliSearch("bagrat") { $0 }   // ["ბაგრატის ტაძარი", "ბაღდათი"] - best first / საუკეთესო პირველი
places.kartuliSearch("wyaltubo") { $0 } // ["წყალტუბო"]
```

### How text is compared / როგორ დარდება ტექსტი

Text and query become lowercase Latin keys (National romanization without apostrophes), so Mtavruli,
Khutsuri and Latin all meet. Query letters follow the Georgian keyboard layout, Shift included, and
common habits: `x` = ხ, `g` = ღ, `dj` = ჯ, `y` = ყ, `w` = წ or ჭ. Without a dictionary, aspirate and
ejective pairs both match: თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ. Cyrillic is not matched.

ტექსტი და მოთხოვნა lowercase ლათინურ გასაღებებად გადადის (ეროვნული რომანიზაცია აპოსტროფების გარეშე),
ამიტომ მთავრული, ხუცური და ლათინური ერთმანეთს ემთხვევა. მოთხოვნის ასოები ქართულ განლაგებას მიჰყვება
(Shift-ითაც) და ჩვევებს: `x` = ხ, `g` = ღ, `dj` = ჯ, `y` = ყ, `w` = წ ან ჭ. ლექსიკონის გარეშე წყვილები
ორივე ემთხვევა: თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ. კირილიცა არ ემთხვევა.

```swift
KartuliSearch().key(for: "ᲑᲐᲦᲓᲐᲗᲘ, ქუთაისი")  // "baghdati kutaisi"
```

### Prefixes, typos and word forms / prefix, შეცდომები და სიტყვის ფორმები

A query word may match the start of a text word. Typos are forgiven by query word length: none for
1-3 letters, one for 4-7, two for 8 or more. Other forms of the same noun match too
(„თბილისში“ finds თბილისი, „ფაილებში“ finds ფაილი), by the confirmed KartuliGrammar rules. All three
are on by default; turn them off in ``KartuliSearch/Options``.

მოთხოვნის სიტყვა შეიძლება ტექსტის სიტყვის დასაწყისს დაემთხვეს. შეცდომები მოთხოვნის სიტყვის სიგრძით
ეპატიება: 1-3 ასო - არც ერთი, 4-7 - ერთი, 8+ - ორი. ერთი სახელის სხვა ფორმებიც ემთხვევა
(„თბილისში“ პოულობს თბილისს, „ფაილებში“ - ფაილს), KartuliGrammar-ის დადასტურებული წესებით.
სამივე ნაგულისხმევად ჩართულია; გამორთვა ``KartuliSearch/Options``-ში შეიძლება.

### Ranking / დალაგება

``Swift/Sequence/kartuliSearch(_:using:by:)`` returns the best matches first: exact 1.0, prefix 0.9,
another noun form 0.85, then typos. Equal scores keep their order.

``Swift/Sequence/kartuliSearch(_:using:by:)`` საუკეთესო დამთხვევებს პირველს აბრუნებს: ზუსტი 1.0,
prefix 0.9, სახელის სხვა ფორმა 0.85, შემდეგ შეცდომები. თანაბარი ქულისას რიგი რჩება.

## Topics

### Searching / ძებნა

- ``Swift/StringProtocol/kartuliMatches(_:)``
- ``Swift/Sequence/kartuliSearch(_:using:by:)``

### Search settings / ძებნის პარამეტრები

- ``KartuliSearch/KartuliSearch``
