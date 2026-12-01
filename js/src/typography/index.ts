// KartuliTypography: Georgian quotes „…“ and word count.
// KartuliTypography: ქართული ბრჭყალები „…“ და სიტყვების თვლა.
//
// Rules (Lasha, 2026-11-29) / წესები:
// - Georgian quotes are „ (U+201E) and “ (U+201C); nested quotes use the same pair.
//   ქართული ბრჭყალებია „ და “; ბრჭყალი ბრჭყალში იგივე წყვილით იწერება.
// - "…", “…” and «…» are fixed only if the content has a Georgian letter. '…' is left as it is.
//   "…", “…” და «…» სწორდება მხოლოდ თუ შიგთავსში ქართული ასოა. '…' უცვლელი რჩება.
// - Dashes, spacing and punctuation are left as they are: this is not a grammar tool.
//   ტირე, ჰარები და პუნქტუაცია უცვლელია: ეს გრამატიკის ინსტრუმენტი არ არის.

import { containsGeorgian } from "../core/index.js";
import { graphemes } from "../core/internal.js";
import { quotes } from "./rules.generated.js";

/** `"nonGeorgianQuotes"` or `"unbalancedQuote"`. / არაქართული ბრჭყალები ან წყვილის გარეშე ბრჭყალი. */
export type KartuliTypographyIssueKind = "nonGeorgianQuotes" | "unbalancedQuote";

/**
 * A typography issue: what is wrong, where (in user-perceived characters), and what to write instead.
 * ტიპოგრაფიული შეცდომა: რა არის არასწორი, სად (ხილულ სიმბოლოებში) და რა უნდა ეწეროს.
 */
export interface KartuliTypographyIssue {
    readonly kind: KartuliTypographyIssueKind;
    /** Offset in user-perceived characters (grapheme clusters). / პოზიცია ხილულ სიმბოლოებში. */
    readonly offset: number;
    readonly found: string;
    /** `null` when there is no automatic fix. / `null`, როცა ავტომატური გასწორება არ არის. */
    readonly suggestion: string | null;
}

/** A fix `kartuliTypographyFixed` can make; for now only `"quotes"`. / გასწორება; ჯერ მხოლოდ `"quotes"`. */
export type KartuliTypographyOption = "quotes";

/** The default fixes: quotes. / ნაგულისხმევი გასწორებები: ბრჭყალები. */
export const kartuliTypographyDefault: readonly KartuliTypographyOption[] = ["quotes"];

type Style = string; // the name in quotes.replaced, or "georgian" / quotes.replaced-ის სახელი, ან "georgian"

const opening = new Map<string, Style>(quotes.replaced.map((q) => [q.open, q.name]));
const closing = new Map<string, Style>(quotes.replaced.map((q) => [q.close, q.name]));

function scan(characters: readonly string[]): { issues: KartuliTypographyIssue[]; replacements: Map<number, string> } {
    const issues: KartuliTypographyIssue[] = [];
    const replacements = new Map<number, string>();
    const stack: { style: Style; offset: number }[] = [];
    const unbalanced = (offset: number) =>
        issues.push({ kind: "unbalancedQuote", offset, found: characters[offset]!, suggestion: null });
    const close = (open: { offset: number }, offset: number) => {
        if (!containsGeorgian(characters.slice(open.offset + 1, offset).join(""))) return;
        replacements.set(open.offset, quotes.open);
        replacements.set(offset, quotes.close);
        issues.push({ kind: "nonGeorgianQuotes", offset: open.offset, found: characters[open.offset]!, suggestion: quotes.open });
        issues.push({ kind: "nonGeorgianQuotes", offset, found: characters[offset]!, suggestion: quotes.close });
    };
    characters.forEach((character, offset) => {
        const top = stack[stack.length - 1];
        if (character === quotes.open) {
            stack.push({ style: "georgian", offset });
        } else if (character === quotes.close && top?.style === "georgian") {
            // “ closes „, otherwise it opens “…”. / “ ხურავს „-ს, სხვა შემთხვევაში ხსნის “…”-ს.
            stack.pop();
        } else if (closing.get(character) !== undefined && top?.style === closing.get(character)) {
            close(stack.pop()!, offset);
        } else if (opening.has(character)) {
            stack.push({ style: opening.get(character)!, offset });
        } else if (closing.has(character)) {
            unbalanced(offset);
        }
    });
    for (const open of stack) unbalanced(open.offset);
    issues.sort((a, b) => a.offset - b.offset);
    return { issues, replacements };
}

/**
 * `text` in Georgian quotes: „text“. / `text` ქართულ ბრჭყალებში: „text“.
 */
export function kartuliQuoted(text: string): string {
    return quotes.open + text + quotes.close;
}

/**
 * The typography issues of `text`. Unbalanced quotes are reported only in text with Georgian letters.
 * `text`-ის ტიპოგრაფიული შეცდომები. წყვილის გარეშე ბრჭყალი მხოლოდ ქართულ ტექსტში ჩანს.
 *
 * ```ts
 * kartuliTypographyIssues('ფილმი "მამა"') // two nonGeorgianQuotes issues, offsets 6 and 11
 * ```
 */
export function kartuliTypographyIssues(text: string): KartuliTypographyIssue[] {
    const { issues } = scan(graphemes(text));
    return containsGeorgian(text) ? issues : issues.filter((issue) => issue.kind !== "unbalancedQuote");
}

/**
 * `text` with its Georgian typography fixed: "…", “…” and «…» around Georgian text become „…“.
 * Dashes and spacing are never changed.
 * `text` გასწორებული ქართული ტიპოგრაფიით: "…", “…” და «…» ქართული ტექსტის გარშემო ხდება „…“.
 * ტირე და ჰარები არასდროს იცვლება.
 *
 * ```ts
 * kartuliTypographyFixed('ფილმი "მამა"') // "ფილმი „მამა“"
 * ```
 */
export function kartuliTypographyFixed(
    text: string,
    options: readonly KartuliTypographyOption[] = kartuliTypographyDefault,
): string {
    if (!options.includes("quotes")) return text;
    const characters = graphemes(text);
    const { replacements } = scan(characters);
    return characters.map((character, offset) => replacements.get(offset) ?? character).join("");
}

const letterOrNumber = /[\p{Alphabetic}\p{N}]/u;

/**
 * The number of words in `text`, counted as in English: a hyphen joins, a number is one word,
 * punctuation and signs are not words.
 * `text`-ის სიტყვების რაოდენობა, როგორც ინგლისურში: დეფისი აერთებს, რიცხვი ერთი სიტყვაა,
 * პუნქტუაცია და ნიშნები სიტყვა არაა.
 *
 * ```ts
 * kartuliWordCount("iPhone-ის ეკრანი 6.1 დიუმია") // 4
 * ```
 */
export function kartuliWordCount(text: string): number {
    return text.split(/\p{White_Space}+/u).filter((word) => letterOrNumber.test(word)).length;
}
