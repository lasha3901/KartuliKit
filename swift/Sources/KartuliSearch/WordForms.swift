// Noun forms in search (G8, S1-S4): stems of romanized keys, from the Grammar endings.
// სახელის ფორმები ძებნაში (G8, S1-S4): რომანიზებული გასაღებების ფუძეები Grammar-ის დაბოლოებებით.
//
// Keys are romanized, so Georgian and Latin queries use the same endings (S3).
// გასაღებები რომანიზებულია, ამიტომ ქართულ და ლათინურ მოთხოვნას ერთი დაბოლოებები აქვს (S3).

import KartuliGrammar

enum WordForms {
    /// Score of a match by another form: below exact (1.0) and prefix (0.9), above typos (0.8 and lower).
    /// სხვა ფორმით დამთხვევის ქულა: ზუსტზე (1.0) და prefix-ზე (0.9) დაბლა, შეცდომებზე (0.8) მაღლა.
    static let score = SearchScores.wordForm

    static let endings = KartuliNoun.formEndings.map(SearchKeys.textKey)
    static let pluralMarker = SearchKeys.textKey(KartuliNoun.pluralMarker)
    static let finalVowels = KartuliNoun.droppedFinalVowels.map(SearchKeys.textKey)
    static let unsyncopated = Dictionary(
        uniqueKeysWithValues: KartuliNoun.unsyncopatedStems.map { (SearchKeys.textKey($0.key), SearchKeys.textKey($0.value)) }
    )

    /// Possible stems of a romanized word key, at least 3 letters (S2).
    /// რომანიზებული სიტყვის შესაძლო ფუძეები, მინიმუმ 3 ასო (S2).
    static func stems(ofKey key: String) -> Set<String> {
        NounStems.stems(
            of: key, endings: endings, pluralMarker: pluralMarker, finalVowels: finalVowels,
            unsyncopated: unsyncopated, length: letterCount
        )
    }

    /// Letters of a romanized key: „sh“, „kh“, „ts“ ... are one Georgian letter.
    /// რომანიზებული გასაღების ასოები: „sh“, „kh“, „ts“ ... ერთი ქართული ასოა.
    static func letterCount(_ key: String) -> Int {
        var count = 0
        var index = key.startIndex
        while index < key.endIndex {
            let next = key.index(after: index)
            if next < key.endIndex, SearchKeys.digraphs[String(key[index...next])] != nil {
                index = key.index(after: next)
            } else {
                index = next
            }
            count += 1
        }
        return count
    }
}
