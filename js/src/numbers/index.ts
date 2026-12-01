// KartuliNumbers: numbers in Georgian words (vigesimal), ordinals, money, alphabetic numerals.
// KartuliNumbers: რიცხვები ქართული სიტყვებით (ოცობითი), რიგობითი, ფული, ანბანური რიცხვები.
//
// Georgian counts in twenties below 100: 21 = ოც-და-ერთი (20 + 1), 99 = ოთხმოც-და-ცხრამეტი (4·20 + 19).
// Before a following number the final ი is dropped: ასი → ას ერთი, ათასი → ათას ცხრაას...
// ქართული 100-მდე ოცობით ითვლის. მომდევნო რიცხვის წინ ბოლო ი იკვეცება: ასი → ას ერთი.

import { convertCodePoint } from "../core/internal.js";
import { alphabeticNumerals, cardinal, money } from "./rules.generated.js";

/**
 * A whole number: `number` (a safe integer) or `bigint`.
 * მთელი რიცხვი: `number` (უსაფრთხო მთელი) ან `bigint`.
 */
export type KartuliInteger = number | bigint;

/**
 * The numbers that have words: -999 999 999 999 999 ... 999 999 999 999 999.
 * რიცხვები, რომლებსაც სიტყვები აქვს.
 */
export const kartuliWordsRange: Readonly<{ min: number; max: number }> = Object.freeze({
    min: -cardinal.maximum,
    max: cardinal.maximum,
});

/**
 * How a number is written next to a noun: `"digits"` („5 ფაილში“) or `"words"` („ხუთ ფაილში“).
 * როგორ იწერება რიცხვი სახელთან: `"digits"` ან `"words"`.
 */
export type KartuliNumberStyle = "digits" | "words";

/** @returns the value as a safe integer, or `undefined`. / მნიშვნელობა უსაფრთხო მთელ რიცხვად, ან `undefined`. */
function integer(n: KartuliInteger): number | undefined {
    if (typeof n === "bigint") {
        return n >= BigInt(Number.MIN_SAFE_INTEGER) && n <= BigInt(Number.MAX_SAFE_INTEGER) ? Number(n) : undefined;
    }
    return Number.isSafeInteger(n) ? n : undefined;
}

const round = cardinal.roundEnding;
const { prefix: ordinalPrefix, suffix: ordinalSuffix, one: ordinalOne } = cardinal.ordinal;

function words(n: number): string {
    if (n < 1000) return belowThousand(n);
    for (const { value, stem } of cardinal.scales) {
        if (n < value) continue;
        const count = Math.floor(n / value), rest = n % value;
        // "ათასი", "მილიონი" for one; "ორი ათასი" otherwise. / ერთისთვის „ათასი“; სხვა შემთხვევაში „ორი ათასი“.
        const head = count === 1 ? stem : `${words(count)} ${stem}`;
        return rest === 0 ? head + round : `${head} ${words(rest)}`;
    }
    throw new Error("unreachable");
}

function belowThousand(n: number): string {
    if (n < 100) return belowHundred(n);
    const stem = cardinal.hundredsStems[Math.floor(n / 100) - 1]!, rest = n % 100;
    return rest === 0 ? stem + round : `${stem} ${belowHundred(rest)}`;
}

function belowHundred(n: number): string {
    if (n < 20) return cardinal.basic[n]!;
    const stem = cardinal.twentiesStems[Math.floor(n / 20) - 1]!, rest = n % 20;
    return rest === 0 ? stem + round : stem + cardinal.twentiesJoiner + cardinal.basic[rest]!;
}

/**
 * `n` in Georgian words, or `undefined` outside `kartuliWordsRange`.
 * `n` ქართული სიტყვებით, ან `undefined` `kartuliWordsRange`-ის გარეთ.
 *
 * ```ts
 * kartuliWords(21)   // "ოცდაერთი"
 * kartuliWords(1985) // "ათას ცხრაას ოთხმოცდახუთი"
 * kartuliWords(-5)   // "მინუს ხუთი"
 * ```
 */
export function kartuliWords(n: KartuliInteger): string | undefined {
    const value = integer(n);
    if (value === undefined || value < kartuliWordsRange.min || value > kartuliWordsRange.max) return undefined;
    return value < 0 ? `${cardinal.minus} ${words(-value)}` : words(value);
}

// Ordinals: only the last word changes; a round number is მე + stem + ე; after a twenties stem with და,
// 1 is მეერთე (ოცდამეერთე), otherwise პირველი (ას პირველი); a multiple of a thousand above one is
// მე + the full multiplier + stem + ე (მეორიათასე).
// რიგობითი: იცვლება მხოლოდ ბოლო სიტყვა; მრგვალი: მე + ფუძე + ე; ოცეულის შემდეგ 1 არის მეერთე,
// სხვაგან პირველი; ათასის ჯერადი (ერთზე მეტი): მე + სრული მამრავლი + ფუძე + ე.
function ordinal(n: number): string {
    if (n === 1) return ordinalOne;
    for (const { value, stem } of cardinal.scales) {
        if (n < value) continue;
        const count = Math.floor(n / value), rest = n % value;
        if (rest === 0) return ordinalPrefix + (count === 1 ? "" : words(count)) + stem + ordinalSuffix;
        const head = count === 1 ? stem : `${words(count)} ${stem}`;
        return `${head} ${ordinal(rest)}`;
    }
    if (n >= 100) {
        const stem = cardinal.hundredsStems[Math.floor(n / 100) - 1]!, rest = n % 100;
        return rest === 0 ? ordinalPrefix + stem + ordinalSuffix : `${stem} ${ordinal(rest)}`;
    }
    if (n >= 20) {
        const stem = cardinal.twentiesStems[Math.floor(n / 20) - 1]!, rest = n % 20;
        return rest === 0 ? ordinalPrefix + stem + ordinalSuffix : stem + cardinal.twentiesJoiner + simpleOrdinal(rest);
    }
    return simpleOrdinal(n);
}

function simpleOrdinal(n: number): string {
    // Drop the final vowel: ორი → ორ, რვა → რვ, ცხრა → ცხრ. / ბოლო ხმოვანი იკვეცება.
    const word = cardinal.basic[n]!;
    const stem = word.endsWith("ი") || word.endsWith("ა") ? word.slice(0, -1) : word;
    return ordinalPrefix + stem + ordinalSuffix;
}

/**
 * `n` as an ordinal in Georgian words, or `undefined` for 0, negative numbers and numbers above the maximum.
 * `n` რიგობითად, ქართული სიტყვებით, ან `undefined` 0-ისთვის, უარყოფითისთვის და მაქსიმუმზე მეტისთვის.
 *
 * ```ts
 * kartuliOrdinalWords(2)    // "მეორე"
 * kartuliOrdinalWords(21)   // "ოცდამეერთე"
 * kartuliOrdinalWords(101)  // "ას პირველი"
 * kartuliOrdinalWords(2000) // "მეორიათასე"
 * ```
 */
export function kartuliOrdinalWords(n: KartuliInteger): string | undefined {
    const value = integer(n);
    if (value === undefined || value < 1 || value > kartuliWordsRange.max) return undefined;
    return ordinal(value);
}

/**
 * `n` as a short written ordinal: 1-ლი, მე-2, 21-ე, 101-ე; `undefined` like `kartuliOrdinalWords`.
 * `n` მოკლე რიგობითი ფორმით: 1-ლი, მე-2, 21-ე, 101-ე.
 */
export function kartuliOrdinalShort(n: KartuliInteger): string | undefined {
    const text = kartuliOrdinalWords(n);
    if (text === undefined) return undefined;
    const value = integer(n)!;
    if (value === 1) return "1-ლი";
    return text.startsWith(ordinalPrefix) ? `${ordinalPrefix}-${value}` : `${value}-${ordinalSuffix}`;
}

/**
 * The script of alphabetic numerals: `"mkhedruli"` (default) or `"asomtavruli"`.
 * ანბანური რიცხვების დამწერლობა: `"mkhedruli"` (ნაგულისხმევი) ან `"asomtavruli"`.
 */
export type KartuliAlphabeticNumeralScript = "mkhedruli" | "asomtavruli";

/**
 * `n` in old Georgian alphabetic numerals (1 ... 10 000, no karagma), or `undefined` outside that range.
 * `n` ძველი ქართული ანბანური რიცხვებით (1 ... 10 000, ქარაგმის გარეშე), ან `undefined` დიაპაზონს გარეთ.
 *
 * ```ts
 * kartuliAlphabeticNumeral(2026) // "ცკვ"
 * kartuliAlphabeticNumeral(2026, "asomtavruli") // "ႺႩႥ"
 * ```
 */
export function kartuliAlphabeticNumeral(
    n: KartuliInteger,
    script: KartuliAlphabeticNumeralScript = "mkhedruli",
): string | undefined {
    const value = integer(n);
    const [low, high] = alphabeticNumerals.range;
    if (value === undefined || value < low || value > high) return undefined;
    let text = "";
    if (value === 10_000) {
        text = alphabeticNumerals.tenThousand;
    } else {
        const digits = [Math.floor(value / 1000) % 10, Math.floor(value / 100) % 10, Math.floor(value / 10) % 10, value % 10];
        const tables = [alphabeticNumerals.thousands, alphabeticNumerals.hundreds, alphabeticNumerals.tens, alphabeticNumerals.units];
        digits.forEach((digit, i) => { if (digit > 0) text += tables[i]![digit - 1]; });
    }
    if (script === "mkhedruli") return text;
    return [...text].map((c) => String.fromCodePoint(convertCodePoint(c.codePointAt(0)!, "asomtavruli"))).join("");
}

/**
 * A currency with Georgian unit names: `"lari"`, `"dollar"`, `"euro"`. / ვალუტა ქართული ერთეულების სახელებით.
 */
export type KartuliCurrency = keyof typeof money.currencies;

/** All currencies. / ყველა ვალუტა. */
export const kartuliCurrencyCases: readonly KartuliCurrency[] = Object.keys(money.currencies) as KartuliCurrency[];

/**
 * An amount of money, stored in minor units (100 = 1.00), that can be said in Georgian words.
 * თანხა წვრილ ერთეულებში (100 = 1.00), რომელიც ქართული სიტყვებით ითქმის.
 *
 * ```ts
 * new KartuliMoney(5, 30, "lari").words() // "ხუთი ლარი და ოცდაათი თეთრი"
 * KartuliMoney.fromMinorUnits(-30, "lari").words() // "მინუს ოცდაათი თეთრი"
 * ```
 */
export class KartuliMoney {
    /** The amount in minor units: 530 is 5.30. / თანხა წვრილ ერთეულებში: 530 არის 5.30. */
    readonly minorUnits: number;
    readonly currency: KartuliCurrency;

    /**
     * `major` whole units and `minor` (0...99) minor units; a negative `major` makes the whole amount negative.
     * `major` მთელი ერთეული და `minor` (0...99) წვრილი; უარყოფითი `major` მთელ თანხას უარყოფითს ხდის.
     */
    constructor(major: number, minor: number, currency: KartuliCurrency) {
        if (!Number.isSafeInteger(major) || !Number.isInteger(minor) || minor < 0 || minor > 99) {
            throw new RangeError("minor must be 0...99 / minor უნდა იყოს 0...99");
        }
        this.minorUnits = major < 0 ? major * 100 - minor : major * 100 + minor;
        this.currency = currency;
    }

    /** An amount from minor units: 530 is 5.30. / თანხა წვრილი ერთეულებიდან. */
    static fromMinorUnits(minorUnits: number, currency: KartuliCurrency): KartuliMoney {
        if (!Number.isSafeInteger(minorUnits)) throw new RangeError("minorUnits must be an integer / მთელი რიცხვი");
        // Built without the constructor, so -30 (minus 30 tetri) is possible too.
        // იქმნება კონსტრუქტორის გარეშე, რომ -30 (მინუს 30 თეთრი) შესაძლებელი იყოს.
        const money: KartuliMoney = Object.create(KartuliMoney.prototype);
        return Object.assign(money, { minorUnits, currency });
    }

    /** Whole units, without the sign. / მთელი ერთეულები, ნიშნის გარეშე. */
    get major(): number { return Math.floor(Math.abs(this.minorUnits) / 100); }
    /** Minor units 0...99, without the sign. / წვრილი ერთეულები 0...99, ნიშნის გარეშე. */
    get minor(): number { return Math.abs(this.minorUnits) % 100; }
    /** ლარი, დოლარი, ევრო */
    get majorUnitName(): string { return money.currencies[this.currency].major; }
    /** თეთრი, ცენტი */
    get minorUnitName(): string { return money.currencies[this.currency].minor; }

    /**
     * The amount in words. A zero part is omitted unless asked for; the noun stays singular (ხუთი ლარი).
     * `undefined` when the amount is too large for words.
     * თანხა სიტყვებით. ნულოვანი ნაწილი გამოტოვებულია, თუ არ ითხოვ; სახელი მხოლობითშია (ხუთი ლარი).
     */
    words(options: { includeZeroMajor?: boolean; includeZeroMinor?: boolean } = {}): string | undefined {
        const majorWords = kartuliWords(this.major), minorWords = kartuliWords(this.minor);
        if (majorWords === undefined || minorWords === undefined) return undefined;
        const parts: string[] = [];
        if (this.major !== 0 || options.includeZeroMajor || this.minor === 0) parts.push(`${majorWords} ${this.majorUnitName}`);
        if (this.minor !== 0 || options.includeZeroMinor) parts.push(`${minorWords} ${this.minorUnitName}`);
        const text = parts.join(` ${money.joiner} `);
        return this.minorUnits < 0 ? `${cardinal.minus} ${text}` : text;
    }
}
