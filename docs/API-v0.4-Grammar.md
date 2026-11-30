# KartuliGrammar v0.4 - design / დიზაინი

Status: **G1-G10 approved and implemented, extra forms confirmed** (2026-11-30) /
სტატუსი: **G1-G10 დადასტურებულია და დაწერილია, დამატებითი ფორმებიც დადასტურებულია**

Goal: the few grammar pieces apps really need, not a full grammar engine and not a spell checker.
მიზანი: გრამატიკის ის ნაწილი, რაც აპებს მართლა სჭირდება. არა სრული გრამატიკა და არა ორთოგრაფიის შემოწმება.

Who needs it / ვის სჭირდება:
- apps: „5 ფაილი წაიშალა“, „ფაილში“, „iPhone-ზე“ in generated text;
- `kartuli-lint`: suggest the right form of a glossary term („ავარიის“ → „საგზაო შემთხვევის“);
- `KartuliSearch`: „თბილისში“ finds „თბილისი“ (waits for v0.4, see Search S-decisions).

Every form below marked ❓ is a guess to confirm. Nothing here is a rule until Lasha confirms it.
ყველა ❓ ფორმა ვარაუდია. არაფერი არის წესი, სანამ Lasha არ დაადასტურებს.

## API sketch / API-ს მონახაზი

```swift
import KartuliGrammar

let file = KartuliNoun("ფაილი")
file.form(.genitive)              // "ფაილის"
file.form(.dative)                // "ფაილს"
file.form(.inside)                // "ფაილში"
file.plural.word                  // "ფაილები"

5.kartuliCounted(file)                          // "5 ფაილი"
5.kartuliCounted(file, .inside)                 // "5 ფაილში"
5.kartuliCounted(file, .inside, inWords: true)  // "ხუთ ფაილში"

// Stems are never guessed: the app gives them (months are built in).
// ფუძე არ გამოიცნობა: აპი აძლევს (თვეები ჩაშენებულია).
KartuliNoun("ფანჯარა", syncopatedStem: "ფანჯრ").form(.genitive)  // "ფანჯრის"
"iPhone".kartuliAttached(.on)                                    // "iPhone-ზე"
```

## Questions / კითხვები (all in one list / ყველა ერთად)

**G1. Cases.** Which do apps need in v0.4? Candidates with ფაილი:
სახელობითი ფაილი, მოთხრობითი ფაილმა ❓, მიცემითი ფაილს ❓, ნათესაობითი ფაილის ❓, მოქმედებითი ფაილით ❓,
ვითარებითი ფაილად ❓, წოდებითი ფაილო ❓. My guess: all except წოდებითი.

**G2. Postpositions.** Which ones, and are these right?
-ში ფაილში, -ზე ფაილზე, -თან ფაილთან, -დან ფაილიდან, -მდე ფაილამდე, -თვის ფაილისთვის, -ვით ფაილივით,
-კენ ფაილისკენ ❓. My guess: -ში -ზე -თან -დან -მდე -თვის.

**G3. Stem changes (ნოემბერი → ნოემბრის).** Is there a rule we can trust (for example, which endings lose
a vowel), or should KartuliKit only use a list of words plus forms the app gives? My recommendation: no guessing;
a built-in list you approve + `stem:` for app words.

**G4. Nouns that end in a vowel.** Please give or correct one full example for each:
- -ა: მანქანა → მანქანამ, მანქანას, მანქანის, მანქანით, მანქანაში, მანქანიდან ❓
- -ე: ხე → ხემ, ხეს, ხის, ხით, ხეში, ხიდან ❓
- -ო: რადიო → რადიომ, რადიოს, რადიოს, რადიოთი, რადიოში, რადიოდან ❓
- -უ: ბუ → ბუმ, ბუს, ბუს, ბუთი, ბუში, ბუდან ❓

**G5. Number + noun with a case.** Digits: „5 ფაილში“, „5 ფაილის“ ❓. Words: does the number change like in
relative time („ხუთ ფაილში“, „ხუთი ფაილის“ ❓)? And „ერთი ფაილი“ or just „ფაილი“?

**G6. Plural.** Only -ები („ფაილები“, „ფაილებში“), or also -ნი / -თა in some cases? My guess: only -ები.

**G7. Latin words and brands.** „iPhone-ზე“, „iPhone-ის“, „Wi-Fi-ით“ ❓: always with a hyphen? Same for numbers:
„5-ში“, „2026-ის“ ❓

**G8. Search.** Should „თბილისში“ find „თბილისი“ only by the rules from G1-G6, or is a simple stem match
(drop the ending) enough?

**G9. Adjectives.** „დიდი ფაილი“ → „დიდ ფაილში“ ❓: needed in v0.4, or later?

**G10. Source.** Is there a grammar book or official source we should cite in docs and tests?

## Answers / პასუხები (Lasha, 2026-11-30)

G1-G10 approved as proposed above. Still open:
- G5: answered: keep the number, „1 ფაილი“ („ერთი“ is natural in Georgian too).
- G8: search stems: separate PR, built on these rules.
- G9: adjectives after v0.4 (answered later, see A1-A3 below).
- G10: no source yet.

## More forms / დამატებითი ფორმები (confirmed in the review of PR #13)

Built by the same patterns (`MoreFormsTests`):
- -ა/-ე/-ო: მანქანად მანქანაზე მანქანასთან მანქანამდე მანქანისთვის; ხედ ხეზე ხესთან ხემდე ხისთვის;
  რადიოდ რადიოზე რადიოსთან რადიომდე რადიოსთვის.
- months: ნოემბერმა ნოემბრით ნოემბრად ნოემბრისთვის.
- plural nominative: მანქანები, ხეები, რადიოები; the plural declines like an -ი noun: ფაილების, ფაილებში.
- number words: ხუთმა ფაილმა, ხუთი ფაილით, რვა ფაილში, ოცდახუთ ფაილში.
- Latin: iPhone-მა, iPhone-იდან, iPhone-თან.


## Adjectives / ზედსართავები (A1-A3, Lasha, 2026-11-30)

`KartuliNoun("ფაილი", adjectives: ["დიდი"])` and `"დიდი".kartuliAdjective(.inside)` (`AdjectiveTests`).

- A1. An adjective that ends in -ი changes like a number word before a noun: დიდი ფაილი, დიდმა ფაილმა, დიდ ფაილს,
  დიდი ფაილის, დიდი ფაილით, დიდ ფაილად, დიდ ფაილში/ფაილზე/ფაილთან/ფაილამდე, დიდი ფაილიდან, დიდი ფაილისთვის.
  No syncope: „წითელი ვაშლის“, „ახალ ფაილში“.
- A2. Adjectives that end in another vowel never change: მწვანე ხემ, მწვანე ხის, მწვანე ხეში, მეორე ფაილში.
- A3. No plural in the adjective: დიდი ფაილები, დიდ ფაილებში. Each adjective agrees: დიდ ახალ ფაილში,
  დიდ მწვანე ხეზე. With numbers: ხუთ დიდ ფაილში, ხუთი დიდი ფაილის.
