// KartuliSearch: search Georgian text however the query is typed: თბილისი, ᲗᲑᲘᲚᲘᲡᲘ, tbilisi, Tbilisi typed on
// the wrong layout (Tbilisi → თბილისი), with typos and in other noun forms (თბილისში).
// KartuliSearch: ქართული ტექსტის ძებნა, როგორც არ უნდა აიკრიფოს მოთხოვნა.
//
// A key is lowercase Latin: Georgian is romanized with the National System without apostrophes. So aspirate and
// ejective pairs are equal in search (თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ): without a dictionary we cannot tell which one
// the user meant, so both match (Lasha, 2026-11-29).
// გასაღები lowercase ლათინურია. ამიტომ ძებნაში თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ: ლექსიკონის გარეშე ვერ გავიგებთ,
// რომელი იგულისხმა მომხმარებელმა, ამიტომ ორივე ემთხვევა.

import { isGeorgianLetter, kartuliNormalized } from "../core/index.js";
import { graphemes } from "../core/internal.js";
import { nounStems, unsyncopatedStems } from "../grammar/internal.js";
import { nounStems as stemRules } from "../grammar/rules.generated.js";
import { kartuliRomanized } from "../translit/index.js";
import { queryLetters, scoring } from "./rules.generated.js";

/**
 * How many typos are forgiven: `"none"`, `"automatic"` (by query word length: 1-3 letters 0, 4-7 one,
 * 8+ two) or `{ maximum: n }`.
 * რამდენი შეცდომა ეპატიება: `"none"`, `"automatic"` (სიტყვის სიგრძით) ან `{ maximum: n }`.
 */
export type KartuliTypoTolerance = "none" | "automatic" | { readonly maximum: number };

/**
 * Search options. / ძებნის პარამეტრები.
 */
export interface KartuliSearchOptions {
    /** `tbil` finds თბილისი (default `true`). / prefix-ით ძებნა. */
    matchesPrefix?: boolean;
    /** Default `"automatic"`. / ნაგულისხმევი `"automatic"`. */
    typoTolerance?: KartuliTypoTolerance;
    /** თბილისში finds თბილისი (default `true`). / სახელის სხვა ფორმები. */
    matchesWordForms?: boolean;
}

const apostrophes = /['’]/gu;
const letterOrNumber = /[\p{Alphabetic}\p{N}]/u;
const digraphs: Readonly<Record<string, readonly string[]>> = queryLetters.digraphs;
const singles: Readonly<Record<string, readonly string[]>> = queryLetters.singles;

function textKey(word: string): string {
    return kartuliRomanized(
        kartuliNormalized(word, ["mtavruliToMkhedruli", "khutsuriToMkhedruli", "removeInvisibles"]),
    ).toLowerCase();
}

function words(text: string): string[] {
    const result: string[] = [];
    let word = "";
    for (const character of graphemes(kartuliNormalized(text, ["removeInvisibles"]))) {
        if (letterOrNumber.test(character)) { word += character; continue; }
        if (word !== "") result.push(word);
        word = "";
    }
    if (word !== "") result.push(word);
    return result;
}

/** The keys a query word may mean (at most maxVariants). / გასაღებები, რასაც მოთხოვნის სიტყვა შეიძლება ნიშნავდეს. */
function queryKeys(word: string): string[] {
    const characters = graphemes(word);
    const fragments: (readonly string[])[] = [];
    for (let index = 0; index < characters.length; index++) {
        const character = characters[index]!;
        if (character === "'" || character === "’") continue;
        if (isGeorgianLetter(character)) { fragments.push([textKey(character)]); continue; }
        if (index + 1 < characters.length) {
            const pair = digraphs[(character + characters[index + 1]).toLowerCase()];
            if (pair !== undefined) { fragments.push(pair); index++; continue; }
        }
        fragments.push(singles[character] ?? singles[character.toLowerCase()] ?? [character.toLowerCase()]);
    }
    let keys = [""];
    for (const options of fragments) {
        const next: string[] = [];
        for (const key of keys) {
            for (const option of options) if (next.length < queryLetters.maxVariants) next.push(key + option);
        }
        keys = next;
    }
    return [...new Set(keys)];
}

/** Letters of a romanized key: a digraph (sh, kh ...) is one letter. / რომანიზებული გასაღების ასოები. */
function letterCount(key: string): number {
    let count = 0;
    for (let index = 0; index < key.length; count++) {
        index += index + 1 < key.length && digraphs[key.slice(index, index + 2)] !== undefined ? 2 : 1;
    }
    return count;
}

const stemTables = {
    endings: stemRules.formEndings.map(textKey),
    pluralMarker: textKey(stemRules.pluralMarker),
    finalVowels: stemRules.droppedFinalVowels.map(textKey),
    unsyncopated: Object.fromEntries(Object.entries(unsyncopatedStems).map(([k, v]) => [textKey(k), textKey(v)])),
    length: letterCount,
};
const stemsOfKey = (key: string) => nounStems(key, stemTables);

/** Damerau-Levenshtein distance (optimal string alignment), or `limit + 1` above `limit`. / შეცდომების რაოდენობა. */
function distance(a: readonly string[], b: readonly string[], limit: number): number {
    if (a.length === b.length && a.every((c, i) => c === b[i])) return 0;
    if (Math.abs(a.length - b.length) > limit) return limit + 1;
    if (a.length === 0) return b.length;
    if (b.length === 0) return a.length;
    let previous2 = new Array<number>(b.length + 1).fill(0);
    let previous = Array.from({ length: b.length + 1 }, (_, j) => j);
    let current = new Array<number>(b.length + 1).fill(0);
    for (let i = 1; i <= a.length; i++) {
        current[0] = i;
        let rowMin = i;
        for (let j = 1; j <= b.length; j++) {
            const cost = a[i - 1] === b[j - 1] ? 0 : 1;
            let value = Math.min(previous[j]! + 1, current[j - 1]! + 1, previous[j - 1]! + cost);
            if (i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) value = Math.min(value, previous2[j - 2]! + 1);
            current[j] = value;
            rowMin = Math.min(rowMin, value);
        }
        if (rowMin > limit) return limit + 1;
        [previous2, previous, current] = [previous, current, previous2];
    }
    return previous[b.length]!;
}

/**
 * Search with options. `new KartuliSearch()` uses the defaults: prefix on, automatic typos, noun forms on.
 * ძებნა პარამეტრებით. `new KartuliSearch()` ნაგულისხმევს იყენებს.
 *
 * ```ts
 * const search = new KartuliSearch();
 * search.matches("tbilisi", "თბილისი") // true
 * search.score("tbil", "თბილისი")       // 0.9
 * search.key("ᲗᲑᲘᲚᲘᲡᲘ, ქუთაისი")         // "tbilisi kutaisi"
 * ```
 */
export class KartuliSearch {
    readonly options: Readonly<Required<KartuliSearchOptions>>;

    constructor(options: KartuliSearchOptions = {}) {
        this.options = Object.freeze({
            matchesPrefix: options.matchesPrefix ?? true,
            typoTolerance: options.typoTolerance ?? "automatic",
            matchesWordForms: options.matchesWordForms ?? true,
        });
    }

    /**
     * The search key of `text`, to store in a database index: words romanized, lowercase, one space between.
     * `text`-ის საძიებო გასაღები ბაზის ინდექსისთვის: სიტყვები რომანიზებული, lowercase, ერთი ჰარით.
     */
    key(text: string): string {
        return words(text).map(textKey).join(" ");
    }

    /** Whether `query` matches `text`. / ემთხვევა თუ არა `query` `text`-ს. */
    matches(query: string, text: string): boolean {
        return this.score(query, text) !== undefined;
    }

    /**
     * The score of `query` in `text` (0...1): 1 exact, 0.9 prefix, 0.85 another noun form, lower with typos;
     * every query word must match, and the result is their average. `undefined` for no match.
     * `query`-ს ქულა `text`-ში (0...1); `undefined`, თუ არ ემთხვევა.
     */
    score(query: string, text: string): number | undefined {
        // Apostrophes (ejective marks) are dropped, so "ts'q'alt'ubo" stays one word.
        // აპოსტროფები იშლება, რომ "ts'q'alt'ubo" ერთ სიტყვად დარჩეს.
        const queryWords = words(query.replace(apostrophes, ""));
        if (queryWords.length === 0) return scoring.exact;
        const textKeys = words(text).map((word) => [...textKey(word)]);
        if (textKeys.length === 0) return undefined;
        const { matchesWordForms } = this.options;
        const textStems = matchesWordForms ? textKeys.map((key) => stemsOfKey(key.join(""))) : [];
        let total = 0;
        for (const word of queryWords) {
            const variants = queryKeys(word).map((key) => [...key]);
            const limit = this.typoLimit(graphemes(word).length);
            let best: number | undefined;
            for (const textKey_ of textKeys) {
                for (const variant of variants) {
                    const value = this.wordScore(variant, textKey_, limit);
                    if (value !== undefined && value > (best ?? -1)) best = value;
                }
            }
            if (matchesWordForms && (best ?? 0) < scoring.wordForm) {
                // Another form of the same noun (S1-S4). / იმავე სახელის სხვა ფორმა.
                const queryStems = new Set(variants.flatMap((variant) => [...stemsOfKey(variant.join(""))]));
                if (textStems.some((stems) => [...stems].some((stem) => queryStems.has(stem)))) best = scoring.wordForm;
            }
            if (best === undefined) return undefined;
            total += best;
        }
        return total / queryWords.length;
    }

    private typoLimit(length: number): number {
        const tolerance = this.options.typoTolerance;
        if (tolerance === "none") return 0;
        if (tolerance === "automatic") return scoring.automaticTypos.find((row) => length >= row.minLength)?.typos ?? 0;
        return Math.max(0, tolerance.maximum);
    }

    private wordScore(query: readonly string[], text: readonly string[], limit: number): number | undefined {
        const startsWith = query.length <= text.length && query.every((c, i) => c === text[i]);
        if (startsWith && query.length === text.length) return scoring.exact;
        if (this.options.matchesPrefix && startsWith) return scoring.prefix;
        if (limit <= 0) return undefined;
        const full = distance(query, text, limit);
        if (full <= limit) return scoring.typo.base - scoring.typo.step * full;
        if (this.options.matchesPrefix && text.length > query.length) {
            // A typo inside a prefix: compare with text prefixes of about the same length.
            // შეცდომა prefix-ში: შედარება ტექსტის თითქმის იმავე სიგრძის დასაწყისებთან.
            let best = limit + 1;
            const high = Math.min(text.length, query.length + limit);
            for (let length = Math.max(1, query.length - limit); length <= high; length++) {
                best = Math.min(best, distance(query, text.slice(0, length), limit));
            }
            if (best <= limit) return scoring.typoInPrefix.base - scoring.typoInPrefix.step * best;
        }
        return undefined;
    }
}

const defaultSearch = new KartuliSearch();

/**
 * Whether `query` matches `text` with the default search.
 * ემთხვევა თუ არა `query` `text`-ს ნაგულისხმევი ძებნით.
 *
 * ```ts
 * kartuliMatches("თბილისი", "tbilisshi") // true
 * ```
 */
export function kartuliMatches(text: string, query: string): boolean {
    return defaultSearch.matches(query, text);
}

/**
 * The items that match `query`, best score first; equal scores keep their order. `by` gives an item's text
 * (default `String(item)`).
 * `query`-ს შესაბამისი ელემენტები, საუკეთესო ქულით პირველი; თანაბარი ქულისას რიგი რჩება.
 *
 * ```ts
 * kartuliSearch(cities, "tbilisi", { by: (city) => city.name })
 * ```
 */
export function kartuliSearch<T>(
    items: Iterable<T>,
    query: string,
    options: { using?: KartuliSearch; by?: (item: T) => string } = {},
): T[] {
    const search = options.using ?? defaultSearch;
    const by = options.by ?? ((item: T) => String(item));
    const scored: { item: T; score: number; offset: number }[] = [];
    let offset = 0;
    for (const item of items) {
        const score = search.score(query, by(item));
        if (score !== undefined) scored.push({ item, score, offset });
        offset++;
    }
    scored.sort((a, b) => (a.score !== b.score ? b.score - a.score : a.offset - b.offset));
    return scored.map((entry) => entry.item);
}
