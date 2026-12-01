// Noun stems for search; shared with KartuliSearch, not part of the public API.
// სახელის ფუძეები ძებნისთვის; KartuliSearch-თანაა საერთო, საჯარო API-ში არ შედის.

import { nounStems as stemRules, nouns } from "./rules.generated.js";

/** Full stems of the syncopated ones: იანვრ → იანვარ. / შეკვეცილი ფუძის სრული ფუძე. */
export const unsyncopatedStems: Readonly<Record<string, string>> = Object.fromEntries(
    Object.entries(nouns.knownStems).map(([word, stem]) => [stem, [...word].slice(0, -1).join("")]),
);

export interface StemTables {
    endings: readonly string[];
    pluralMarker: string;
    finalVowels: readonly string[];
    unsyncopated: Readonly<Record<string, string>>;
    length: (stem: string) => number;
}

/** The Georgian tables. / ქართული ცხრილები. */
export const georgianStemTables: StemTables = {
    endings: stemRules.formEndings,
    pluralMarker: stemRules.pluralMarker,
    finalVowels: stemRules.droppedFinalVowels,
    unsyncopated: unsyncopatedStems,
    length: (stem) => [...stem].length,
};

/**
 * Possible noun stems of `word`: remove one ending, then the plural marker, then optionally one final vowel;
 * map a syncopated stem back; keep stems of at least `minimumStemLength` letters.
 * `word`-ის შესაძლო ფუძეები: ერთი დაბოლოება, მერე მრავლობითის ნიშანი, მერე, სურვილისამებრ, ბოლო ხმოვანი.
 */
export function nounStems(word: string, tables: StemTables): Set<string> {
    const bases = [word];
    for (const ending of tables.endings) {
        if (word.endsWith(ending)) bases.push(word.slice(0, word.length - ending.length));
    }
    // The plural: ფაილებ(ში) → ფაილ. / მრავლობითი.
    for (const base of [...bases]) {
        if (base.endsWith(tables.pluralMarker)) bases.push(base.slice(0, base.length - tables.pluralMarker.length));
    }
    const result = new Set<string>();
    for (const base of bases) {
        const candidates = [base];
        // The final vowel: მანქანა → მანქან. / ბოლო ხმოვანი.
        for (const vowel of tables.finalVowels) {
            if (base.endsWith(vowel)) candidates.push(base.slice(0, base.length - vowel.length));
        }
        for (const candidate of candidates) result.add(tables.unsyncopated[candidate] ?? candidate);
    }
    return new Set([...result].filter((stem) => tables.length(stem) >= stemRules.minimumStemLength));
}
