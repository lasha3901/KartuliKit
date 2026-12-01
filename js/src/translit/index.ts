// KartuliTranslit: official romanization (National System 2002) and fixing text typed with the wrong keyboard layout.
// KartuliTranslit: ოფიციალური რომანიზაცია (ეროვნული სისტემა 2002) და არასწორ განლაგებაზე აკრეფილი ტექსტის გასწორება.
//
// The National System was adopted in February 2002 by the State Department of Geodesy and Cartography and the
// Institute of Linguistics, approved by Presidential Decree No. 109 (24 February 2011); BGN/PCGN use it since 2009.
// ეროვნული სისტემა მიღებულია 2002 წლის თებერვალში, დამტკიცებულია პრეზიდენტის №109 ბრძანებულებით
// (2011 წლის 24 თებერვალი); 2009-დან იყენებს BGN/PCGN-იც.

import { convertCodePoint, scriptOfCodePoint } from "../core/internal.js";
import { keyboardGeorgianQwerty, romanization } from "./rules.generated.js";

/**
 * How ejective letters (კ პ ტ ყ წ ჭ) are marked: `"none"` (default, `tsqaltubo`), `"apostrophe"` (`ts'q'alt'ubo`)
 * or `"typographicApostrophe"` (`k’akheti`).
 * როგორ აღინიშნება მკვეთრები (კ პ ტ ყ წ ჭ): `"none"` (ნაგულისხმევი), `"apostrophe"` ან `"typographicApostrophe"`.
 */
export type KartuliEjectiveMark = keyof typeof romanization.ejectiveMarks;

/**
 * A romanization: the National System (2002), with or without ejective marks.
 * რომანიზაცია: ეროვნული სისტემა (2002), მკვეთრების ნიშნით ან მის გარეშე.
 */
export interface KartuliRomanization {
    ejectiveMark?: KartuliEjectiveMark;
}

/** The National System without ejective marks (default): `tsqaltubo`. / ეროვნული სისტემა ნიშნების გარეშე (ნაგულისხმევი). */
export const kartuliRomanizationNational: Readonly<KartuliRomanization> = Object.freeze({ ejectiveMark: "none" });

/** The National System with ASCII apostrophes: `ts'q'alt'ubo`. / ეროვნული სისტემა ASCII აპოსტროფით. */
export const kartuliRomanizationNationalWithApostrophes: Readonly<KartuliRomanization> = Object.freeze({
    ejectiveMark: "apostrophe",
});

interface Entry { readonly latin: string; readonly ejective: boolean }

const entries: ReadonlyMap<string, Entry> = new Map(
    [...romanization.letters, ...romanization.archaic].map((e) => [
        e.georgian,
        { latin: e.latin, ejective: "ejective" in e && e.ejective === true },
    ]),
);

/**
 * The Latin for one Mkhedruli letter (archaic letters included), or `undefined` for anything else.
 * ერთი მხედრული ასოს (არქაულების ჩათვლით) ლათინური, ან `undefined` სხვა სიმბოლოსთვის.
 *
 * ```ts
 * latin("წ") // "ts"
 * latin("წ", kartuliRomanizationNationalWithApostrophes) // "ts'"
 * ```
 */
export function latin(letter: string, romanization: KartuliRomanization = kartuliRomanizationNational): string | undefined {
    const entry = entries.get(letter);
    if (entry === undefined) return undefined;
    return entry.ejective ? entry.latin + markOf(romanization) : entry.latin;
}

function markOf(options: KartuliRomanization): string {
    return romanization.ejectiveMarks[options.ejectiveMark ?? romanization.defaultEjectiveMark];
}

/**
 * `text` romanized with the National System (2002). No Georgian letter remains: Mtavruli becomes uppercase Latin,
 * Khutsuri is read like Mkhedruli, other text is kept.
 * `text`-ის რომანიზაცია ეროვნული სისტემით (2002). ქართული ასო არ რჩება: მთავრული ხდება დიდი ლათინური,
 * ხუცური მხედრულივით იკითხება, სხვა ტექსტი რჩება.
 *
 * ```ts
 * kartuliRomanized("წყალტუბო") // "tsqaltubo"
 * kartuliRomanized("წყალტუბო", kartuliRomanizationNationalWithApostrophes) // "ts'q'alt'ubo"
 * kartuliRomanized("ᲗᲑᲘᲚᲘᲡᲘ") // "TBILISI"
 * ```
 */
export function kartuliRomanized(
    text: string,
    romanization: KartuliRomanization = kartuliRomanizationNational,
): string {
    let result = "";
    for (const character of text) {
        const codePoint = character.codePointAt(0)!;
        const script = scriptOfCodePoint(codePoint);
        if (script === "mtavruli" || script === "asomtavruli" || script === "nuskhuri") {
            // Khutsuri is read like Mkhedruli; Mtavruli becomes uppercase Latin.
            // ხუცური მხედრულივით იკითხება; მთავრული ხდება დიდი ლათინური.
            const value = latin(String.fromCodePoint(convertCodePoint(codePoint, "mkhedruli")), romanization);
            if (value !== undefined) {
                result += script === "mtavruli" ? value.toUpperCase() : value;
                continue;
            }
        }
        result += latin(character, romanization) ?? character;
    }
    return result;
}

/**
 * Which way to re-type text: `"latinToGeorgian"` (`gamarjoba` → `გამარჯობა`) or `"georgianToLatin"`.
 * რა მიმართულებით გადაიკრიფოს ტექსტი: `"latinToGeorgian"` ან `"georgianToLatin"`.
 */
export type KartuliLayoutConversion = "latinToGeorgian" | "georgianToLatin";

const unshifted: Readonly<Record<string, string>> = keyboardGeorgianQwerty.unshifted;
const shifted: Readonly<Record<string, string>> = keyboardGeorgianQwerty.shifted;
const keyForLetter: ReadonlyMap<string, string> = new Map(
    [...Object.entries(unshifted), ...Object.entries(shifted)].map(([key, letter]) => [letter, key]),
);

function georgianForKey(key: string): string | undefined {
    const letter = shifted[key] ?? unshifted[key];
    if (letter !== undefined) return letter;
    // Shift + a key without its own shifted letter types the unshifted letter.
    // Shift + კლავიში, რომელსაც საკუთარი Shift-ასო არ აქვს, Shift-ის გარეშე ასოს კრეფს.
    const lower = key.toLowerCase();
    return lower !== key ? unshifted[lower] : undefined;
}

/**
 * `text` re-typed as if the other keyboard layout (Georgian QWERTY, the same on macOS and iOS) had been active.
 * `text` ისე აკრეფილი, თითქოს მეორე განლაგება (ქართული QWERTY, ერთნაირი macOS-ზე და iOS-ზე) ყოფილიყო ჩართული.
 *
 * ```ts
 * kartuliKeyboardLayoutFixed("gamarjoba", "latinToGeorgian") // "გამარჯობა"
 * kartuliKeyboardLayoutFixed("saqarTvelo", "latinToGeorgian") // "საქართველო"
 * kartuliKeyboardLayoutFixed("თბილისი", "georgianToLatin") // "Tbilisi"
 * ```
 */
export function kartuliKeyboardLayoutFixed(text: string, conversion: KartuliLayoutConversion): string {
    let result = "";
    for (const character of text) {
        const mapped = conversion === "latinToGeorgian" ? georgianForKey(character) : keyForLetter.get(character);
        result += mapped ?? character;
    }
    return result;
}
