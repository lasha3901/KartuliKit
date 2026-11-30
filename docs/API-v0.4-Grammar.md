# KartuliGrammar v0.4 - design / დიზაინი

Status: **draft, all questions G1-G10 open** (no code until answered) /
სტატუსი: **დრაფტი, კითხვები G1-G10 ღიაა** (კოდი პასუხების შემდეგ)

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
file.form(.genitive)              // "ფაილის"   ❓
file.form(.dative)                // "ფაილს"    ❓
file.form(.postposition(.inside)) // "ფაილში"   ❓
file.plural                       // "ფაილები"  ❓ G6

5.kartuliCounted(file)                          // "5 ფაილი"  (singular after a number, confirmed for money)
5.kartuliCounted(file, .postposition(.inside))  // "5 ფაილში" ❓ G5
5.kartuliCounted(file, numbers: .words, .postposition(.inside)) // "ხუთ ფაილში" ❓ G5

// Words the rules get wrong: the app gives the forms. / სიტყვები, სადაც წესი ცდება: ფორმებს აპი აძლევს.
KartuliNoun("ნოემბერი", stem: "ნოემბრ")          // ❓ G3
"iPhone".kartuliAttached(.postposition(.on))   // "iPhone-ზე" ❓ G7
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
- -ე: ტელეფონი is -ი; for -ე e.g. ხე → ხემ, ხეს, ხის, ხით, ხეში, ხიდან ❓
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
