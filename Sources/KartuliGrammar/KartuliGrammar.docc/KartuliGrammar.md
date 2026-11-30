# ``KartuliGrammar``

Noun cases and postpositions, adjectives, number + noun, Latin words with Georgian endings.

ბრუნვები და თანდებულები, ზედსართავები, რიცხვი + სახელი, ლათინური სიტყვები ქართული დაბოლოებით.

## Overview

The few grammar pieces apps need for generated text. Not a full grammar and not a spell checker. Stems that
lose a vowel are never guessed: the app passes them, or the word is in the built-in list (months).

ის მცირე გრამატიკა, რაც აპებს გენერირებული ტექსტისთვის სჭირდება. არა სრული გრამატიკა და არა ორთოგრაფია.
ფუძის კვეცა არასდროს გამოიცნობა: ფუძეს აპი აძლევს, ან სიტყვა ჩაშენებულ სიაშია (თვეები).

```swift
import KartuliGrammar

KartuliNoun("ფაილი").form(.inside)                        // "ფაილში"
KartuliNoun("მანქანა").form(.genitive)                    // "მანქანის"
KartuliNoun("ფაილი").plural.form(.inside)                 // "ფაილებში"
KartuliNoun("ფაილი", adjectives: ["დიდი"]).form(.inside)  // "დიდ ფაილში"
5.kartuliCounted(KartuliNoun("ფაილი"), .inside)           // "5 ფაილში"
"iPhone".kartuliAttached(.on)                             // "iPhone-ზე"
```

## Topics

### Nouns / სახელები

- ``KartuliNoun``
- ``KartuliNounForm``

### Search stems / ძებნის ფუძეები

- ``NounStems``
