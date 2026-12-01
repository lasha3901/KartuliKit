# ``KartuliDictionary``

Turn Georgian typed in Latin letters into Georgian script with a word list: `gamarjoba` → „გამარჯობა“, `kudi` → „ქუდი“.

ლათინურიდან ქართულად, სიტყვების სიით: `gamarjoba` → „გამარჯობა“, `kudi` → „ქუდი“.

## Overview

Letter by letter, `kudi` can be „ქუდი“ or „კუდი“ and `chiti` „ჩიტი“ or „ჩითი“. KartuliDictionary keeps about
200 000 Georgian word forms with how often each is used, and picks the most frequent word that fits.
The module is optional: it bundles a ~6 MB word list, and apps that don't import it pay nothing.

ასო-ასო `kudi` შეიძლება იყოს „ქუდიც“ და „კუდიც“. KartuliDictionary-ში დაახლოებით 200 000 ქართული ფორმაა
სიხშირეებით და ირჩევს ყველაზე ხშირ შესაფერის სიტყვას. მოდული არასავალდებულოა: მასში ~6 MB სიაა.

```swift
import KartuliDictionary

"gamarjoba, rogor xar?".kartuliFromInformalLatin()  // "გამარჯობა, როგორ ხარ?"
"tbilisshi".kartuliFromInformalLatin()              // "თბილისში"
"axali iPhone".kartuliFromInformalLatin()           // "ახალი iPhone"
"kudi".kartuliInformalCandidates()                  // ["ქუდი", "კუდი"]
KartuliWordList.shared.frequency(of: "ქუდი")      // 4561
```

### Letters / ასოები

The same letters as KartuliSearch: `x` = ხ, `w` = წ or ჭ, `y` = ყ, `q` = ყ, `c` = ც, `f` = ფ, the digraphs
`ch sh kh gh ts dz zh dj`, `tch` = ჭ, and the Shift letters of the Georgian layout (`R W T S J Z C`).
A word that is not in the list is converted letter by letter: t→თ, k→ქ, p→პ, ch→ჩ, ts→ც, tch→ჭ, f→ფ.
A word with a digit or a capital letter after the first one (`iPhone`, `MP3`, `OK`) stays Latin. Capitals that are
Shift letters on the Georgian keyboard (C J R S T W Z) count as those letters when the word is in the list:
`mSvenieri` → მშვენიერი.

იგივე ასოები, რაც KartuliSearch-ში. სიაში არმყოფი სიტყვა ასო-ასო გადადის: t→თ, k→ქ, p→პ, ch→ჩ, ts→ც,
tch→ჭ, f→ფ. სიტყვა ციფრით ან დიდი ასოთი პირველის შემდეგ (`iPhone`, `MP3`, `OK`) ლათინურად რჩება.

### Data / მონაცემები

Hunspell ka (MIT; GeoWordsDatabase, MIT; Crúbadán by Kevin Scannell, CC BY 4.0) and Irakli's
Frequency_Dictionary_GE_363_202 (MIT). See `NOTICE` in the repository.

## Topics

### Converting / გადაყვანა

- ``Swift/StringProtocol/kartuliFromInformalLatin(dictionary:)``
- ``Swift/StringProtocol/kartuliInformalCandidates(limit:dictionary:)``

### Word list / სიტყვების სია

- ``KartuliWordList``
