# Georgian word list / ქართული სიტყვების სია

`words.tsv`: about 200 000 Georgian word forms, one per line, `form<TAB>count`, sorted by UTF-8 bytes
(= Unicode code points). `count` is how many times the form was seen in the frequency list; `0` means the
form is only in the Hunspell dictionary. Used by `KartuliDictionary` (informal Latin → Georgian).

`words.tsv`: დაახლოებით 200 000 ქართული სიტყვის ფორმა, თითო ხაზზე, `ფორმა<TAB>რაოდენობა`, დალაგებული
UTF-8 ბაიტებით. `რაოდენობა` - რამდენჯერ შეგვხვდა ფორმა სიხშირის სიაში; `0` - ფორმა მხოლოდ Hunspell-შია.

## Sources / წყაროები (approved by Lasha 2026-12-01)

| Source | License |
|---|---|
| Hunspell ka, [gamag/ka_GE.spell](https://github.com/gamag/ka_GE.spell), file `index.dic` of npm [`dictionary-ka`](https://www.npmjs.com/package/dictionary-ka) 2.0.0 | MIT; generated from [GeoWordsDatabase](https://github.com/bumbeishvili/GeoWordsDatabase) (MIT) and [Crúbadán](http://crubadan.org/languages/ka) by Kevin Scannell (CC BY 4.0) |
| [irakli97/Frequency_Dictionary_GE_363_202](https://github.com/irakli97/Frequency_Dictionary_GE_363_202), file `Frequency_Dictionary_GE_363_202.txt` | MIT |

Words = every Hunspell entry + every frequency-list form seen at least 50 times (D5) + the forms added by hand
in [`extra-words.json`](extra-words.json) (Lasha, e.g. ოკ for `ok`). Only the 33 modern
Mkhedruli letters. Credits: [NOTICE](../../../NOTICE).

## Rebuilding / თავიდან აწყობა

```sh
node rules/tools/build-dictionary.mjs <path>/dictionary-ka/index.dic <path>/Frequency_Dictionary_GE_363_202.txt
```

It writes `rules/data/dictionary/words.tsv` and the copy that SwiftPM bundles,
`swift/Sources/KartuliDictionary/Resources/words.tsv` (a test checks they are equal).
The file is data, not a language rule: do not edit it by hand.

წერს `rules/data/dictionary/words.tsv`-ს და მის ასლს Swift-ისთვის (ტესტი ამოწმებს, რომ ერთნაირია).
ხელით არ შეცვალო.
