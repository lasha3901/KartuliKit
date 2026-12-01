// KartuliGrammar: noun cases and postpositions, plural, adjectives, number + noun.
// KartuliGrammar: ბრუნვები და თანდებულები, მრავლობითი, ზედსართავები, რიცხვი + სახელი.
//
// Stems that lose a vowel (ნოემბერი → ნოემბრის) are never guessed: only the built-in list (months)
// or a `syncopatedStem` given by the app.
// ხმოვანდაკარგული ფუძეები (ნოემბერი → ნოემბრის) არასდროს გამოიცნობა: მხოლოდ ჩაშენებული სია (თვეები)
// ან აპის მიცემული `syncopatedStem`.

import { kartuliWords, type KartuliInteger, type KartuliNumberStyle } from "../numbers/index.js";
import { georgianStemTables, nounStems } from "./internal.js";
import { adjectives as adjectiveRules, nouns } from "./rules.generated.js";

/**
 * A noun form: the cases (without the vocative) and the postpositions -ში (inside), -ზე (on), -თან (at),
 * -დან (from), -მდე (until), -თვის (for).
 * სახელის ფორმა: ბრუნვები (წოდებითის გარეშე) და თანდებულები.
 */
export type KartuliNounForm = (typeof nouns.forms)[number];

/** All noun forms. / სახელის ყველა ფორმა. */
export const kartuliNounFormCases: readonly KartuliNounForm[] = nouns.forms;

type Base = "word" | "stem" | "vowelStem";
interface FormRule { readonly base: Base; readonly ending: string }
interface NounClass { readonly finalLetters: readonly string[]; readonly plural: FormRule; readonly forms: Readonly<Record<KartuliNounForm, FormRule>> }

const classes: readonly NounClass[] = nouns.classes;
const knownStems: Readonly<Record<string, string>> = nouns.knownStems;
const attachedEndings: Readonly<Record<KartuliNounForm, string>> = nouns.attached.endings;

const lastLetter = (text: string): string | undefined => [...text].pop();
const withoutLast = (text: string): string => [...text].slice(0, -1).join("");
const nounClass = (word: string) => {
    const last = lastLetter(word);
    return last === undefined ? undefined : classes.find((c) => c.finalLetters.includes(last));
};

/**
 * A Latin word, brand or number with a Georgian ending after a hyphen: iPhone-ზე, 5-ში, 2026-ის.
 * ლათინური სიტყვა, ბრენდი ან რიცხვი ქართული დაბოლოებით დეფისის შემდეგ: iPhone-ზე, 5-ში, 2026-ის.
 */
export function kartuliAttached(text: string, form: KartuliNounForm): string {
    const ending = attachedEndings[form];
    return ending === "" ? text : text + nouns.attached.separator + ending;
}

/**
 * An adjective (or number word) in the form it takes before a noun in `form`. Only words ending in ი change
 * (დიდ ფაილში, დიდმა ფაილმა); other vowels never change (მწვანე ხეზე).
 * ზედსართავი (ან რიცხვითი სახელი) სახელის წინ `form` ფორმაში. იცვლება მხოლოდ ი-ზე დაბოლოებული.
 */
export function kartuliAdjective(text: string, form: KartuliNounForm): string {
    if (lastLetter(text) !== adjectiveRules.changingFinalLetter) return text;
    const rule: FormRule = adjectiveRules.forms[form];
    return (rule.base === "word" ? text : withoutLast(text)) + rule.ending;
}

/**
 * A noun, with optional adjectives before it, in any form.
 * არსებითი სახელი, სურვილისამებრ ზედსართავებით, ნებისმიერ ფორმაში.
 *
 * ```ts
 * new KartuliNoun("ფაილი").form("inside") // "ფაილში"
 * new KartuliNoun("ნოემბერი").form("genitive") // "ნოემბრის" (built-in stem)
 * new KartuliNoun("ფაილი", { adjectives: ["დიდი"] }).form("inside") // "დიდ ფაილში"
 * new KartuliNoun("iPhone").form("on") // "iPhone-ზე"
 * ```
 */
export class KartuliNoun {
    /** The nominative: ფაილი. / სახელობითი. */
    readonly word: string;
    /** The stem without a vowel, if the noun has one: ნოემბრ. / ხმოვანდაკარგული ფუძე. */
    readonly syncopatedStem: string | undefined;
    /** Adjectives before the noun, in the nominative: დიდი. / ზედსართავები სახელობითში. */
    readonly adjectives: readonly string[];

    constructor(word: string, options: { syncopatedStem?: string; adjectives?: readonly string[] } = {}) {
        this.word = word;
        this.syncopatedStem = options.syncopatedStem ?? knownStems[word];
        this.adjectives = options.adjectives ?? [];
    }

    /** The phrase in `form`; each adjective agrees. / ფრაზა `form` ფორმაში; ყოველი ზედსართავი ეთანხმება. */
    form(form: KartuliNounForm): string {
        const noun = this.nounForm(form);
        if (this.adjectives.length === 0) return noun;
        return [...this.adjectives.map((adjective) => kartuliAdjective(adjective, form)), noun].join(" ");
    }

    /** The plural (-ები only); adjectives stay as they are. / მრავლობითი (მხოლოდ -ები). */
    get plural(): KartuliNoun {
        if (this.word === "") return this;
        const nounClass_ = nounClass(this.word);
        const word = nounClass_ === undefined
            ? this.word + nouns.attached.separator + nouns.attached.plural
            : this.apply(nounClass_.plural);
        return new KartuliNoun(word, { adjectives: this.adjectives });
    }

    private nounForm(form: KartuliNounForm): string {
        if (this.word === "") return this.word;
        const nounClass_ = nounClass(this.word);
        // Not a Georgian vowel at the end (a brand, a number): attach with a hyphen.
        // ბოლოში ქართული ხმოვანი არ არის (ბრენდი, რიცხვი): დეფისით მიებმება.
        if (nounClass_ === undefined) return kartuliAttached(this.word, form);
        return this.apply(nounClass_.forms[form]);
    }

    private apply(rule: FormRule): string {
        switch (rule.base) {
            case "word": return this.word + rule.ending;
            case "stem": return withoutLast(this.word) + rule.ending;
            case "vowelStem": return (this.syncopatedStem ?? withoutLast(this.word)) + rule.ending;
        }
    }
}

/**
 * `n` with `noun` in `form`; the noun stays singular. With `numbers: "words"` the number is in words and
 * agrees like an adjective.
 * `n` `noun`-თან ერთად `form` ფორმაში; სახელი მხოლობითშია. `numbers: "words"`-ით რიცხვი სიტყვებითაა
 * და ზედსართავივით ეთანხმება.
 *
 * ```ts
 * kartuliCounted(5, new KartuliNoun("ფაილი"), "inside") // "5 ფაილში"
 * kartuliCounted(5, new KartuliNoun("ფაილი"), "inside", { numbers: "words" }) // "ხუთ ფაილში"
 * ```
 */
export function kartuliCounted(
    n: KartuliInteger,
    noun: KartuliNoun,
    form: KartuliNounForm = "nominative",
    options: { numbers?: KartuliNumberStyle } = {},
): string {
    const nounForm = noun.form(form);
    const words = options.numbers === "words" ? kartuliWords(n) : undefined;
    return words === undefined ? `${n} ${nounForm}` : `${kartuliAdjective(words, form)} ${nounForm}`;
}

/**
 * Possible noun stems of the word form `text`, for search: ფაილებში → ფაილ.
 * სიტყვის ფორმის შესაძლო ფუძეები ძებნისთვის: ფაილებში → ფაილ.
 */
export function kartuliNounStems(text: string): Set<string> {
    return nounStems(text, georgianStemTables);
}
