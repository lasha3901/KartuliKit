// Helpers shared by the KartuliKit modules; not part of the public API (not in package.json "exports").
// KartuliKit-ის მოდულების საერთო დამხმარეები; საჯარო API-ში არ შედის (package.json "exports"-ში არ არის).

import type { KartuliScript } from "./index.js";
import { scripts as scriptRanges } from "./rules.generated.js";

const scriptOrder: readonly KartuliScript[] = [
    "mkhedruli", "mtavruli", "asomtavruli", "nuskhuri", "latin", "cyrillic",
];

const ranges: ReadonlyArray<readonly [KartuliScript, number, number]> = scriptOrder.flatMap((script) =>
    scriptRanges.scripts[script].map(([low, high]) => [script, parseInt(low, 16), parseInt(high, 16)] as const),
);

export const invisibles: ReadonlySet<number> = new Set(scriptRanges.invisibles.map((hex) => parseInt(hex, 16)));

const alphabetic = /\p{Alphabetic}/u;

/**
 * The script of one code point, or `null` for digits, punctuation, spaces and other scripts.
 * ერთი სიმბოლოს დამწერლობა, ან `null` ციფრებისთვის, პუნქტუაციისთვის, ჰარისა და სხვა დამწერლობებისთვის.
 */
export function scriptOfCodePoint(codePoint: number): KartuliScript | null {
    for (const [script, low, high] of ranges) {
        if (codePoint < low || codePoint > high) continue;
        // Latin and Cyrillic count only letters. / ლათინური და კირილიცა მხოლოდ ასოებს ითვლის.
        if (script === "latin" || script === "cyrillic") {
            return alphabetic.test(String.fromCodePoint(codePoint)) ? script : null;
        }
        return script;
    }
    return null;
}

// Unicode orders all four Georgian scripts the same way, so each letter maps by its offset.
// Unicode-ში ოთხივე ქართული დამწერლობა ერთი რიგითაა, ამიტომ ასოები ოფსეტით ემთხვევა.
const scriptStart: Partial<Record<KartuliScript, number>> = {
    mkhedruli: 0x10d0,
    mtavruli: 0x1c90,
    asomtavruli: 0x10a0,
    nuskhuri: 0x2d00,
};

export function convertCodePoint(codePoint: number, to: KartuliScript): number {
    const from = scriptOfCodePoint(codePoint);
    const fromStart = from === null ? undefined : scriptStart[from];
    const toStart = scriptStart[to];
    if (fromStart === undefined || toStart === undefined) return codePoint;
    const result = codePoint - fromStart + toStart;
    // Letters without a form in the target script stay. / ასო, რომელსაც სამიზნე დამწერლობაში ფორმა არ აქვს, რჩება.
    return scriptOfCodePoint(result) === to ? result : codePoint;
}


const segmenter: { segment(text: string): Iterable<{ segment: string }> } | undefined =
    typeof Intl !== "undefined" && "Segmenter" in Intl
        ? new (Intl as unknown as { Segmenter: new (locale?: string, options?: object) => { segment(text: string): Iterable<{ segment: string }> } }).Segmenter(undefined, { granularity: "grapheme" })
        : undefined;

/**
 * The user-perceived characters (grapheme clusters) of `text`, like Swift's `Character`s; code points where
 * `Intl.Segmenter` is missing.
 * `text`-ის ხილული სიმბოლოები (grapheme cluster), როგორც Swift-ის `Character`; `Intl.Segmenter`-ის გარეშე - code point-ები.
 */
export function graphemes(text: string): string[] {
    return segmenter === undefined ? [...text] : Array.from(segmenter.segment(text), (s) => s.segment);
}
