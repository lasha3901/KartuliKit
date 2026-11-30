# KartuliSearch: word forms (v0.4, G8) / სიტყვის ფორმები ძებნაში

Status: **design draft**, questions S1-S4 for Lasha. No code until they are answered.
სტატუსი: **დიზაინის პროექტი**, კითხვები S1-S4. კოდი პასუხების შემდეგ.

## Problem / პრობლემა

Today search finds „თბილისში“ by the query „თბილის“ (prefix), but the query „თბილისში“ does not
find „თბილისი“, and „იანვარში“ does not find „იანვრის“.

დღეს „თბილის“ პოულობს „თბილისში“-ს (prefix), მაგრამ „თბილისში“ ვერ პოულობს „თბილისი“-ს,
„იანვარში“ კი - „იანვრის“-ს.

## Idea / იდეა

G8 answer: built on the confirmed Grammar rules (G1-G6), not a free-form stemmer.

1. `KartuliGrammar` gets the reverse of `KartuliNoun.form(_:)`: possible stems of a word form.
   ```swift
   "თბილისში".kartuliNounStems   // ["თბილის"]
   "იანვრის".kartuliNounStems    // ["იანვარ"]   (known syncopated stems, G3)
   "მანქანით".kartuliNounStems   // ["მანქან"]
   "ფაილებში".kartuliNounStems   // ["ფაილ"]     (plural -ებ-)
   ```
   Endings, longest first: ისთვის/სთვის/თვის, იდან/დან, ამდე/მდე, სთან/თან, ში, ზე, ის, ით/თი, ად/დ,
   მა/მ, ს, ი, ა, ე, ო, უ; before them an optional plural ებ.
2. `KartuliSearch.Options` gets `matchesWordForms: Bool`. When on, a query word also matches a text
   word if both have a common stem. Score 0.85: lower than an exact match (1.0) and a prefix (0.9),
   higher than a typo (0.8 and lower).
3. `KartuliSearch` depends on `KartuliGrammar` (Grammar depends only on Core and Numbers).
4. Nouns only. Verbs, adjectives (G9) and names with a hyphen ending (iPhone-ზე) stay as today.

## Questions / კითხვები (one at a time / სათითაოდ)

- **S1.** Default on? Example of a wrong match: „ბანკი“ (bank) and „ბანკა“ (jar) both have the stem
  ბანკ. Recommendation: on by default; exact forms still rank first.
- **S2.** Shortest stem. „ხეზე“ → ხ, „მზე“ → მზ would match too much. Recommendation: at least 3 letters,
  otherwise only exact match / prefix as today.
- **S3.** Latin queries: should „tbilisshi“ (romanized) also use word forms?
  Recommendation: yes, the same endings in National System romanization.
- **S4.** Does the plural (ფაილებში → ფაილ) belong here too? Recommendation: yes.

## Answers / პასუხები (Lasha, 2026-11-30)

- S1: on by default („იყოს ჩართული“).
- S2: stem at least 3 letters („კი მინიმუმ 3 ასო“).
- S3: Latin queries use word forms too („კი“).
