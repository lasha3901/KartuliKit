# kartulikit-dictionary

Latin → Georgian with a word list of about 200 000 forms and frequencies.
An optional companion of [`kartulikit`](https://www.npmjs.com/package/kartulikit), kept separate because the
list is large (~1 MB download, ~6.5 MB unpacked). Same rules and test cases as the Swift module `KartuliDictionary`.

ლათინურიდან ქართულად, დაახლოებით 200 000 ფორმის სიით. `kartulikit`-ის არასავალდებულო დამატება.

```sh
npm install kartulikit-dictionary
```

```ts
import { kartuliFromInformalLatin, kartuliInformalCandidates, KartuliWordList } from "kartulikit-dictionary";

kartuliFromInformalLatin("gamarjoba, rogor xar?");  // "გამარჯობა, როგორ ხარ?"
kartuliFromInformalLatin("tbilisshi");              // "თბილისში"
kartuliFromInformalLatin("axali iPhone");           // "ახალი iPhone"
kartuliInformalCandidates("kudi");                  // ["ქუდი", "კუდი"]
KartuliWordList.shared.frequency("ქუდი");           // 4561
```

- Letters as in `kartulikit/search`: `x` = ხ, `w` = წ/ჭ, `y` = ყ, `q` = ყ, `c` = ც, `f` = ფ, `ch sh kh gh ts dz zh dj`,
  `tch` = ჭ, and the Shift letters `R W T S J Z C`.
- The most frequent fitting word wins. A word not in the list is converted letter by letter:
  t→თ, k→ქ, p→პ, ch→ჩ, ts→ც, tch→ჭ, f→ფ.
- A word with a digit or a capital letter after the first one (`iPhone`, `MP3`, `OK`) stays Latin. Capitals that are
  Shift letters on the Georgian keyboard (C J R S T W Z) count as those letters when the word is in the list:
  `mSvenieri` → მშვენიერი.

The list is loaded and parsed on first use (about 0.2 s and ~50 MB of memory in Node 22).

## Data and license / მონაცემები და ლიცენზია

Code: Apache-2.0. The word list is built from Hunspell ka by Gabriel Margiani (MIT; from GeoWordsDatabase by
Dato Bumbeishvili, MIT, and An Crúbadán by Kevin Scannell, CC BY 4.0) and Frequency_Dictionary_GE_363_202 by
Irakli (MIT). See `NOTICE`.
