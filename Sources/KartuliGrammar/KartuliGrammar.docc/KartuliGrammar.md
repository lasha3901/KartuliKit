# ``KartuliGrammar``

Noun cases and postpositions, adjectives, number + noun, Latin words with Georgian endings.

ბრუნვები და თანდებულები, ზედსართავები, რიცხვი + სახელი, ლათინური სიტყვები ქართული დაბოლოებით.

## Overview

The few grammar pieces apps need for generated text („5 ფაილში“, „iPhone-ზე“). Not a full grammar and
not a spell checker. Stems that lose a vowel are never guessed: the app passes them, or the word is in the
built-in list (months).

ის მცირე გრამატიკა, რაც აპებს გენერირებული ტექსტისთვის სჭირდება („5 ფაილში“, „iPhone-ზე“). არა სრული
გრამატიკა და არა ორთოგრაფია. ფუძის კვეცა არასდროს გამოიცნობა: ფუძეს აპი აძლევს, ან სიტყვა ჩაშენებულ
სიაშია (თვეები).

```swift
import KartuliGrammar

KartuliNoun("ბაღდათი").form(.inside)                     // "ბაღდათში"
KartuliNoun("ფაილი").form(.inside)                        // "ფაილში"
KartuliNoun("ფაილი", adjectives: ["დიდი"]).form(.inside)  // "დიდ ფაილში"
5.kartuliCounted(KartuliNoun("ფაილი"), .inside)           // "5 ფაილში"
"iPhone".kartuliAttached(.on)                             // "iPhone-ზე"
```

### Cases and postpositions / ბრუნვები და თანდებულები

``KartuliNounForm`` has the cases (without the vocative) and the postpositions -ში -ზე -თან -დან -მდე -თვის.
The forms follow the noun's last letter. A final -ა or -ე drops before -ის, -ით and -იდან (მანქანის, ხის);
-ო and -უ always stay (რადიოს, რადიოთი, რადიოდან). The plural is -ები and declines again.

``KartuliNounForm`` შეიცავს ბრუნვებს (წოდებითის გარეშე) და თანდებულებს -ში -ზე -თან -დან -მდე -თვის.
ფორმები სიტყვის ბოლო ასოზეა დამოკიდებული. ბოლო -ა ან -ე იკვეცება -ის, -ით და -იდან-ის წინ (მანქანის, ხის);
-ო და -უ ყოველთვის რჩება (რადიოს, რადიოთი, რადიოდან). მრავლობითი -ები-თია და ისევ იბრუნვის.

| | ფაილი | მანქანა | ხე | რადიო |
|---|---|---|---|---|
| ``KartuliNounForm/ergative`` | ფაილმა | მანქანამ | ხემ | რადიომ |
| ``KartuliNounForm/dative`` | ფაილს | მანქანას | ხეს | რადიოს |
| ``KartuliNounForm/genitive`` | ფაილის | მანქანის | ხის | რადიოს |
| ``KartuliNounForm/instrumental`` | ფაილით | მანქანით | ხით | რადიოთი |
| ``KartuliNounForm/inside`` | ფაილში | მანქანაში | ხეში | რადიოში |
| ``KartuliNounForm/from`` | ფაილიდან | მანქანიდან | ხიდან | რადიოდან |
| ``KartuliNounForm/for`` | ფაილისთვის | მანქანისთვის | ხისთვის | რადიოსთვის |

```swift
KartuliNoun("ფაილი").plural.form(.inside)                        // "ფაილებში"
KartuliNoun("ნოემბერი").form(.genitive)                          // "ნოემბრის" - built-in / ჩაშენებული
KartuliNoun("ფანჯარა", syncopatedStem: "ფანჯრ").form(.genitive)  // "ფანჯრის"
```

### Adjectives / ზედსართავები

Before a noun an adjective ending in -ი changes like a number word; adjectives ending in another vowel never
change. Each adjective agrees, and the plural does not change them.

სახელის წინ -ი-ზე დაბოლოებული ზედსართავი რიცხვითი სახელივით იცვლება; სხვა ხმოვანზე დაბოლოებული არასდროს
იცვლება. ყოველი ზედსართავი ეთანხმება, მრავლობითი კი მათ არ ცვლის.

```swift
KartuliNoun("ფაილი", adjectives: ["დიდი"]).form(.ergative)          // "დიდმა ფაილმა"
KartuliNoun("ფაილი", adjectives: ["დიდი"]).form(.genitive)          // "დიდი ფაილის"
KartuliNoun("ხე", adjectives: ["მწვანე"]).form(.dative)              // "მწვანე ხეს"
KartuliNoun("ფაილი", adjectives: ["დიდი"]).plural.form(.inside)     // "დიდ ფაილებში"
```

### Number + noun / რიცხვი + სახელი

The noun stays singular after a number. With number words, the number agrees like an adjective.

რიცხვის შემდეგ სახელი მხოლობითშია. სიტყვებით დაწერილი რიცხვი ზედსართავივით ეთანხმება.

```swift
5.kartuliCounted(KartuliNoun("ფაილი"))                           // "5 ფაილი"
5.kartuliCounted(KartuliNoun("ფაილი"), .inside, numbers: .words) // "ხუთ ფაილში"
5.kartuliCounted(KartuliNoun("ფაილი"), .genitive, numbers: .words) // "ხუთი ფაილის"
```

### Latin words and numbers / ლათინური სიტყვები და რიცხვები

A brand, a Latin word or a number takes the ending after a hyphen.

ბრენდი, ლათინური სიტყვა ან რიცხვი დაბოლოებას დეფისის შემდეგ იღებს.

```swift
"iPhone".kartuliAttached(.from)      // "iPhone-იდან"
"1984".kartuliAttached(.genitive)    // "1984-ის"
5.kartuliCounted(KartuliNoun("iPhone"), .on)  // "5 iPhone-ზე"
```

## Topics

### Nouns / სახელები

- ``KartuliNoun``
- ``KartuliNounForm``

### Adjectives / ზედსართავები

- ``Swift/StringProtocol/kartuliAdjective(_:)``

### Numbers and Latin words / რიცხვები და ლათინური სიტყვები

- ``Swift/BinaryInteger/kartuliCounted(_:_:numbers:)``
- ``Swift/StringProtocol/kartuliAttached(_:)``

### Search stems / ძებნის ფუძეები

- ``Swift/StringProtocol/kartuliNounStems``
