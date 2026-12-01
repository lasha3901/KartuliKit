// kartulikit-dictionary: Latin → Georgian with a word list (Swift: KartuliDictionary).
// kartulikit-dictionary: ლათინურიდან ქართულად სიტყვების სიით (Swift: KartuliDictionary).
//
// Rules D1-D5 (Lasha, 2026-12-01), see docs/API-v1.1-Dictionary.md. Data credits: NOTICE.
// წესები D1-D5 (ლაშა, 2026-12-01), იხ. docs/API-v1.1-Dictionary.md. მონაცემების ავტორები: NOTICE.

import { informalLetters } from "./rules.generated.js";
import { wordsTSV } from "./words.generated.js";

/**
 * About 200 000 Georgian word forms with how often each one is used.
 * დაახლოებით 200 000 ქართული სიტყვის ფორმა, თითოეულის სიხშირით.
 *
 * ```ts
 * KartuliWordList.shared.contains("ქუდი");       // true
 * KartuliWordList.shared.frequency("ქუდი");      // 4561
 * ```
 */
export class KartuliWordList {
    static #shared: KartuliWordList | undefined;

    /** The bundled word list, read on first use. / ჩაშენებული სია, იკითხება პირველ გამოყენებაზე. */
    static get shared(): KartuliWordList {
        return (KartuliWordList.#shared ??= new KartuliWordList(wordsTSV));
    }

    readonly #forms: string[] = [];
    readonly #counts: number[] = [];

    /**
     * A list from `form<TAB>count` lines sorted by code points.
     * სია `ფორმა<TAB>რაოდენობა` ხაზებიდან, დალაგებული კოდური წერტილებით.
     */
    constructor(tsv: string) {
        for (const line of tsv.split("\n")) {
            if (line === "") continue;
            const tab = line.indexOf("\t");
            this.#forms.push(tab < 0 ? line : line.slice(0, tab));
            this.#counts.push(tab < 0 ? 0 : Number(line.slice(tab + 1)) || 0);
        }
    }

    /** The number of word forms. / სიტყვის ფორმების რაოდენობა. */
    get count(): number {
        return this.#forms.length;
    }

    /** `true` if the list has this exact form. / `true`, თუ სიაში ზუსტად ეს ფორმაა. */
    contains(form: string): boolean {
        return this.indexOf(form) !== undefined;
    }

    /**
     * How many times the form was seen in the frequency list; `0` for a Hunspell-only form, `undefined` if it is not in the list.
     * რამდენჯერ შეგვხვდა ფორმა სიხშირის სიაში; `0` - მხოლოდ Hunspell-შია, `undefined` - სიაში არ არის.
     */
    frequency(form: string): number | undefined {
        const index = this.indexOf(form);
        return index === undefined ? undefined : this.#counts[index];
    }

    /** @internal */
    indexOf(form: string): number | undefined {
        const index = this.#lowerBound(form);
        return this.#forms[index] === form ? index : undefined;
    }

    /** @internal */
    hasPrefix(prefix: string): boolean {
        return this.#forms[this.#lowerBound(prefix)]?.startsWith(prefix) ?? false;
    }

    /** @internal */
    formAt(index: number): string {
        return this.#forms[index]!;
    }

    /** @internal */
    countAt(index: number): number {
        return this.#counts[index]!;
    }

    // UTF-16 order = code point order for Georgian (all in the BMP). / ქართულისთვის UTF-16-ის რიგი = კოდური წერტილების რიგი.
    #lowerBound(key: string): number {
        let low = 0;
        let high = this.#forms.length;
        while (low < high) {
            const middle = (low + high) >>> 1;
            if (this.#forms[middle]! < key) low = middle + 1;
            else high = middle;
        }
        return low;
    }
}

/** Options of {@link kartuliFromInformalLatin}. / {@link kartuliFromInformalLatin}-ის პარამეტრები. */
export interface KartuliFromInformalLatinOptions {
    /** The word list. Default {@link KartuliWordList.shared}. / სიტყვების სია. */
    wordList?: KartuliWordList;
}

/** Options of {@link kartuliInformalCandidates}. / {@link kartuliInformalCandidates}-ის პარამეტრები. */
export interface KartuliInformalCandidatesOptions {
    /** The most candidates returned. Default 5. / მაქსიმალური რაოდენობა. ნაგულისხმევად 5. */
    limit?: number;
    /** The word list. Default {@link KartuliWordList.shared}. / სიტყვების სია. */
    wordList?: KartuliWordList;
}

/**
 * Turns Georgian typed in Latin letters into Georgian script: each Latin word becomes the most frequent Georgian word whose letters fit;
 * a word not in the list is converted letter by letter (t→თ, k→ქ, p→პ, ch→ჩ, ts→ც, tch→ჭ, f→ფ). A Latin word with a
 * digit or a capital letter after the first one (`iPhone`, `MP3`, `OK`) stays Latin; Shift letters C J R S T W Z inside a word
 * are read as on the Georgian keyboard when the word is in the list (`mSvenieri` → მშვენიერი).
 *
 * ლათინური ასოებით აკრეფილ ქართულს გადაიყვანს ქართულ ასოებზე: თითოეული სიტყვა ხდება ყველაზე ხშირი შესაფერისი ქართული სიტყვა; სიაში არმყოფი
 * ასო-ასო გადადის. სიტყვა ციფრით ან დიდი ასოთი პირველის შემდეგ ლათინურად რჩება.
 *
 * ```ts
 * kartuliFromInformalLatin("gamarjoba, rogor xar?");  // "გამარჯობა, როგორ ხარ?"
 * kartuliFromInformalLatin("axali iPhone");           // "ახალი iPhone"
 * ```
 */
export function kartuliFromInformalLatin(text: string, options: KartuliFromInformalLatinOptions = {}): string {
    const wordList = options.wordList ?? KartuliWordList.shared;
    return text.replace(/[A-Za-z0-9]+/g, (word) => convert(word, wordList));
}

/**
 * Georgian words from the list that this one Latin word can be, most frequent first; empty when nothing fits.
 * სიის ქართული სიტყვები, რომლებიც ეს ერთი ლათინური სიტყვა შეიძლება იყოს, ხშირი პირველი; ცარიელი, თუ არაფერი ერგება.
 *
 * ```ts
 * kartuliInformalCandidates("kudi");  // ["ქუდი", "კუდი"]
 * ```
 */
export function kartuliInformalCandidates(word: string, options: KartuliInformalCandidatesOptions = {}): string[] {
    const limit = options.limit ?? 5;
    if (limit <= 0 || !/^[A-Za-z0-9]+$/.test(word)) return [];
    const wordList = options.wordList ?? KartuliWordList.shared;
    return candidates(word, wordList).slice(0, limit).map((index) => wordList.formAt(index));
}

// MARK: - Letters and search / ასოები და ძებნა

/** Georgian letters for the units starting at `index`, longest first. / ქართული ასოები `index`-ზე, გრძელი პირველი. */
function options(word: string, index: number): Array<[length: number, letters: readonly string[]]> {
    const result: Array<[number, readonly string[]]> = [];
    for (const length of [3, 2]) {
        if (index + length > word.length) continue;
        const letters = informalLetters.units[word.slice(index, index + length).toLowerCase()];
        if (letters) result.push([length, letters]);
    }
    const char = word[index]!;
    const single = informalLetters.singles[char] ?? informalLetters.singles[char.toLowerCase()];
    if (single) result.push([1, single]);
    return result;
}

/** Indexes of all fitting forms, most frequent first (ties: code point order). / შესაფერისი ფორმების ინდექსები. */
function candidates(word: string, wordList: KartuliWordList): number[] {
    const found = new Set<number>();
    const walk = (index: number, prefix: string): void => {
        if (index === word.length) {
            const form = wordList.indexOf(prefix);
            if (form !== undefined) found.add(form);
            return;
        }
        for (const [length, letters] of options(word, index)) {
            for (const letter of letters) {
                const next = prefix + letter;
                if (wordList.hasPrefix(next)) walk(index + length, next);
            }
        }
    };
    walk(0, "");
    return [...found].sort((a, b) => wordList.countAt(b) - wordList.countAt(a) || a - b);
}

/** Capitals that are Shift letters on the Georgian keyboard (S = შ). / დიდი ასოები, რომლებიც ქართულ განლაგებაზე Shift-ის ასოებია. */
const SHIFT_LETTERS = /[CJRSTWZ]/g;

/** One Latin word → Georgian (D2, D3). / ერთი ლათინური სიტყვა → ქართული. */
function convert(word: string, wordList: KartuliWordList): string {
    if (/[0-9]/.test(word) || /[A-Z]/.test(word.slice(1).replace(SHIFT_LETTERS, ""))) return word;
    const best = candidates(word, wordList)[0];
    if (best !== undefined) return wordList.formAt(best);
    // Only Shift letters inside (mSvenieri) but no list word: stays Latin (iTunes).
    // შიგნით მხოლოდ Shift-ის ასოები (mSvenieri), მაგრამ სიაში არ არის: ლათინურად რჩება (iTunes).
    if (/[A-Z]/.test(word.slice(1))) return word;
    // Not in the list: letter by letter, longest unit first, first letter of each (D2).
    // სიაში არ არის: ასო-ასო, ჯერ გრძელი ერთეული, თითოეულის პირველი ასო (D2).
    let result = "";
    let index = 0;
    while (index < word.length) {
        const option = options(word, index)[0];
        if (option) {
            result += option[1][0];
            index += option[0];
        } else {
            result += word[index];
            index += 1;
        }
    }
    return result;
}
