// KartuliCasing: case conversion with control over Georgian letters.
// KartuliCasing: რეგისტრის გადაყვანა ქართული ასოების კონტროლით.
//
// Since Unicode 11, `"ქართული".toUpperCase()` returns Mtavruli ("ᲥᲐᲠᲗᲣᲚᲘ"). Mtavruli is used for whole
// words or phrases to emphasize them (headings), so uppercasing to Mtavruli is the default. Some fonts
// lack Mtavruli, and some UI uppercases labels on its own (CSS `text-transform: uppercase`);
// `"preserve"` keeps Mkhedruli for those cases. `toLowerCase()` already turns Mtavruli into Mkhedruli.
//
// Unicode 11-დან `"ქართული".toUpperCase()` მთავრულს აბრუნებს ("ᲥᲐᲠᲗᲣᲚᲘ"). მთავრულით მთლიანი სიტყვა ან
// ფრაზა იწერება გამოსაკვეთად (სათაურები), ამიტომ ნაგულისხმევად uppercase მთავრულს იძლევა. ზოგ შრიფტს
// მთავრული არ აქვს და ზოგი UI წარწერებს თავად ადიდებს (CSS `text-transform: uppercase`); ასეთ დროს
// `"preserve"` მხედრულს ტოვებს. `toLowerCase()` მთავრულს უკვე მხედრულად აქცევს.

import { scriptOfCodePoint } from "../core/internal.js";

/**
 * What uppercasing does with Mkhedruli: `"mtavruli"` (default) or `"preserve"`.
 * რას აკეთებს uppercase მხედრულთან: `"mtavruli"` (ნაგულისხმევი) ან `"preserve"`.
 */
export type KartuliUppercasing = "mtavruli" | "preserve";

/**
 * `text` uppercased. Latin is always uppercased; Mkhedruli becomes Mtavruli unless `georgian` is
 * `"preserve"`; Khutsuri keeps Unicode casing (Nuskhuri → Asomtavruli).
 * `text` uppercase-ში. ლათინური ყოველთვის დიდდება; მხედრული ხდება მთავრული, თუ `georgian` არ არის
 * `"preserve"`; ხუცური Unicode-ის რეგისტრს მისდევს (ნუსხური → ასომთავრული).
 *
 * ```ts
 * kartuliUppercased("Save შენახვა") // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
 * kartuliUppercased("iPhone-ის ეკრანი", { georgian: "preserve" }) // "IPHONE-ის ეკრანი"
 * ```
 */
export function kartuliUppercased(text: string, options: { georgian?: KartuliUppercasing } = {}): string {
    if ((options.georgian ?? "mtavruli") === "mtavruli") return text.toUpperCase();
    // Uppercase only the runs that are not Mkhedruli, so context-dependent mappings
    // (for example "ß" → "SS") still work inside each run.
    // uppercase მხოლოდ არა-მხედრულ მონაკვეთებზე, რომ კონტექსტური წესები
    // (მაგალითად "ß" → "SS") თითოეულ მონაკვეთში იმუშაოს.
    let result = "";
    let run = "";
    let runIsMkhedruli: boolean | null = null;
    const flush = () => {
        result += runIsMkhedruli ? run : run.toUpperCase();
        run = "";
    };
    for (const character of text) {
        const isMkhedruli = scriptOfCodePoint(character.codePointAt(0)!) === "mkhedruli";
        if (isMkhedruli !== runIsMkhedruli) { flush(); runIsMkhedruli = isMkhedruli; }
        run += character;
    }
    flush();
    return result;
}

/**
 * Whether `text` has a Mtavruli letter.
 * აქვს თუ არა `text`-ს მთავრული ასო.
 */
export function containsMtavruli(text: string): boolean {
    for (const character of text) {
        if (scriptOfCodePoint(character.codePointAt(0)!) === "mtavruli") return true;
    }
    return false;
}
