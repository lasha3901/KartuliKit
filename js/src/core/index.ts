// KartuliCore: scripts, mixed-script words, script conversion, normalization.
// KartuliCore: დამწერლობები, შერეული სიტყვები, დამწერლობის გადაყვანა, ნორმალიზაცია.

import { convertCodePoint, invisibles, scriptOfCodePoint } from "./internal.js";

/**
 * A script KartuliKit tells apart: the four Georgian scripts, Latin and Cyrillic.
 * დამწერლობა, რომელსაც KartuliKit არჩევს: ოთხი ქართული, ლათინური და კირილიცა.
 */
export type KartuliScript = "mkhedruli" | "mtavruli" | "asomtavruli" | "nuskhuri" | "latin" | "cyrillic";

/**
 * All scripts, in the order used to break ties.
 * ყველა დამწერლობა, იმ რიგით, რომლითაც თანაბრობა წყდება.
 */
export const kartuliScriptCases: readonly KartuliScript[] = [
    "mkhedruli", "mtavruli", "asomtavruli", "nuskhuri", "latin", "cyrillic",
];

/**
 * Whether the script is one of the Georgian scripts.
 * არის თუ არა დამწერლობა ქართული.
 */
export function isGeorgian(script: KartuliScript): boolean {
    return script !== "latin" && script !== "cyrillic";
}

/**
 * The script of the first character of `character`.
 * `character`-ის პირველი სიმბოლოს დამწერლობა.
 *
 * ```ts
 * kartuliScript("ქ") // "mkhedruli"
 * kartuliScript("Ქ") // "mtavruli"
 * kartuliScript("5") // null
 * ```
 */
export function kartuliScript(character: string): KartuliScript | null {
    const codePoint = character.codePointAt(0);
    return codePoint === undefined ? null : scriptOfCodePoint(codePoint);
}

/**
 * Whether the first character is a letter of a Georgian script.
 * არის თუ არა პირველი სიმბოლო ქართული დამწერლობის ასო.
 */
export function isGeorgianLetter(character: string): boolean {
    const script = kartuliScript(character);
    return script !== null && isGeorgian(script);
}

function* codePoints(text: string): Generator<number> {
    for (const character of text) yield character.codePointAt(0)!;
}

/**
 * The scripts of the letters in `text`.
 * `text`-ის ასოების დამწერლობები.
 *
 * ```ts
 * kartuliScripts("Hello გამარჯობა") // Set { "latin", "mkhedruli" }
 * ```
 */
export function kartuliScripts(text: string): Set<KartuliScript> {
    const result = new Set<KartuliScript>();
    for (const codePoint of codePoints(text)) {
        const script = scriptOfCodePoint(codePoint);
        if (script !== null) result.add(script);
    }
    return result;
}

/**
 * The script with the most letters in `text`; a tie goes to the earlier script in `kartuliScriptCases`.
 * დამწერლობა, რომელსაც `text`-ში ყველაზე მეტი ასო აქვს; თანაბრობისას - `kartuliScriptCases`-ში უფრო ადრე მყოფი.
 *
 * ```ts
 * dominantKartuliScript("Right of Way - საგზაო წესები") // "mkhedruli"
 * ```
 */
export function dominantKartuliScript(text: string): KartuliScript | null {
    const counts = new Map<KartuliScript, number>();
    for (const codePoint of codePoints(text)) {
        const script = scriptOfCodePoint(codePoint);
        if (script !== null) counts.set(script, (counts.get(script) ?? 0) + 1);
    }
    let best: KartuliScript | null = null;
    for (const script of kartuliScriptCases) {
        const count = counts.get(script);
        if (count !== undefined && (best === null || count > counts.get(best)!)) best = script;
    }
    return best;
}

/**
 * Whether `text` has a letter of any Georgian script.
 * აქვს თუ არა `text`-ს რომელიმე ქართული დამწერლობის ასო.
 */
export function containsGeorgian(text: string): boolean {
    for (const codePoint of codePoints(text)) {
        const script = scriptOfCodePoint(codePoint);
        if (script !== null && isGeorgian(script)) return true;
    }
    return false;
}

const wordCharacter = /[\p{Alphabetic}\p{N}\-']/u;

/**
 * The words of `text` that mix Georgian with another script, for example a Latin look-alike letter.
 * A brand with a Georgian ending (`iPhone-ის`) is reported too: the caller decides.
 * `text`-ის სიტყვები, რომლებშიც ქართული სხვა დამწერლობასთანაა შერეული (მაგ. ლათინური მსგავსი ასო).
 * ბრენდი ქართული დაბოლოებით (`iPhone-ის`) ასევე ჩანს: გადაწყვეტს გამომძახებელი.
 *
 * ```ts
 * kartuliMixedScriptWords("თბილისი და ქუთaისი") // ["ქუთaისი"]
 * ```
 */
export function kartuliMixedScriptWords(text: string): string[] {
    const words: string[] = [];
    let word = "";
    const flush = () => {
        if (word === "") return;
        const scripts = [...kartuliScripts(word)];
        if (scripts.some(isGeorgian) && scripts.some((s) => !isGeorgian(s))) words.push(word);
        word = "";
    };
    for (const character of text) {
        if (wordCharacter.test(character)) word += character;
        else flush();
    }
    flush();
    return words;
}

/**
 * `text` with the letters of every Georgian script converted to `to`. Other characters stay.
 * `text`, რომლის ყველა ქართული დამწერლობის ასო `to`-შია გადაყვანილი. სხვა სიმბოლოები რჩება.
 *
 * ```ts
 * kartuliConverted("ᲗᲑᲘᲚᲘᲡᲘ", "mkhedruli") // "თბილისი"
 * kartuliConverted("ქართველი", "asomtavruli") // "ႵႠႰႧႥႤႪႨ"
 * ```
 */
export function kartuliConverted(text: string, to: KartuliScript): string {
    let result = "";
    for (const codePoint of codePoints(text)) result += String.fromCodePoint(convertCodePoint(codePoint, to));
    return result;
}

/**
 * One normalization step. / ნორმალიზაციის ერთი ნაბიჯი.
 * - `mtavruliToMkhedruli`: ᲗᲑᲘᲚᲘᲡᲘ → თბილისი
 * - `khutsuriToMkhedruli`: ႵႠႰႧႥႤႪႨ → ქართველი
 * - `removeInvisibles`: removes U+200B, U+200C, U+200D, U+2060, U+FEFF, U+00AD / შლის უხილავ სიმბოლოებს
 * - `collapseWhitespace`: runs of whitespace become one space, trimmed / ჰარების ჯგუფი ერთ ჰარად, კიდეები იშლება
 */
export type KartuliNormalizationOption =
    | "mtavruliToMkhedruli"
    | "khutsuriToMkhedruli"
    | "removeInvisibles"
    | "collapseWhitespace";

/**
 * The default normalization: Mtavruli to Mkhedruli and no invisible characters.
 * ნაგულისხმევი ნორმალიზაცია: მთავრული მხედრულად და უხილავი სიმბოლოების გარეშე.
 */
export const kartuliNormalizationDefault: readonly KartuliNormalizationOption[] = [
    "mtavruliToMkhedruli",
    "removeInvisibles",
];

const whitespace = /\p{White_Space}/u;

/**
 * `text` normalized before comparing, storing or searching it.
 * ნორმალიზებული `text` შედარებამდე, შენახვამდე ან ძებნამდე.
 *
 * ```ts
 * kartuliNormalized("ᲗᲑᲘᲚᲘ​ᲡᲘ") // "თბილისი"
 * kartuliNormalized("  საგზაო \n შემთხვევა ", ["collapseWhitespace"]) // "საგზაო შემთხვევა"
 * ```
 */
export function kartuliNormalized(
    text: string,
    options: readonly KartuliNormalizationOption[] = kartuliNormalizationDefault,
): string {
    const has = new Set(options);
    let result = "";
    let pendingSpace = false;
    for (let codePoint of codePoints(text)) {
        if (has.has("removeInvisibles") && invisibles.has(codePoint)) continue;
        const script = scriptOfCodePoint(codePoint);
        if (
            (script === "mtavruli" && has.has("mtavruliToMkhedruli")) ||
            ((script === "asomtavruli" || script === "nuskhuri") && has.has("khutsuriToMkhedruli"))
        ) {
            codePoint = convertCodePoint(codePoint, "mkhedruli");
        }
        const character = String.fromCodePoint(codePoint);
        if (has.has("collapseWhitespace") && whitespace.test(character)) {
            pendingSpace = result !== "";
            continue;
        }
        if (pendingSpace) { result += " "; pendingSpace = false; }
        result += character;
    }
    return result;
}
