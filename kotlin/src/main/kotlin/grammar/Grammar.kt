// KartuliGrammar: noun cases and postpositions, plural, adjectives, number + noun.
// KartuliGrammar: ბრუნვები და თანდებულები, მრავლობითი, ზედსართავები, რიცხვი + სახელი.
//
// Stems that lose a vowel (ნოემბერი → ნოემბრის) are never guessed: only the built-in list (months)
// or a `syncopatedStem` given by the app.
// ხმოვანდაკარგული ფუძეები (ნოემბერი → ნოემბრის) არასდროს გამოიცნობა: მხოლოდ ჩაშენებული სია (თვეები)
// ან აპის მიცემული `syncopatedStem`.

package com.lashasoft.kartulikit.grammar

import com.lashasoft.kartulikit.core.list
import com.lashasoft.kartulikit.core.map
import com.lashasoft.kartulikit.core.string
import com.lashasoft.kartulikit.numbers.KartuliNumberStyle
import com.lashasoft.kartulikit.numbers.kartuliWords

/**
 * A noun form: the cases (without the vocative) and the postpositions.
 * სახელის ფორმა: ბრუნვები (წოდებითის გარეშე) და თანდებულები.
 */
public enum class KartuliNounForm(internal val id: String) {
    /** სახელობითი: ფაილი */ NOMINATIVE("nominative"),
    /** მოთხრობითი: ფაილმა */ ERGATIVE("ergative"),
    /** მიცემითი: ფაილს */ DATIVE("dative"),
    /** ნათესაობითი: ფაილის */ GENITIVE("genitive"),
    /** მოქმედებითი: ფაილით */ INSTRUMENTAL("instrumental"),
    /** ვითარებითი: ფაილად */ ADVERBIAL("adverbial"),
    /** -ში: ფაილში */ INSIDE("inside"),
    /** -ზე: ფაილზე */ ON("on"),
    /** -თან: ფაილთან */ AT("at"),
    /** -დან: ფაილიდან */ FROM("from"),
    /** -მდე: ფაილამდე */ UNTIL("until"),
    /** -თვის: ფაილისთვის */ FOR("for"),
}

private val nouns = SharedRules.nouns
private val attached = nouns.map("attached")
private val separator = attached.string("separator")

private class FormRule(val base: String, val ending: String)

private fun rule(map: Map<String, Any?>) = FormRule(map.string("base"), map.string("ending"))

private class NounClass(val finalLetters: List<String>, val plural: FormRule, val forms: Map<KartuliNounForm, FormRule>)

private val classes: List<NounClass> = nouns.list<Map<String, Any?>>("classes").map { c ->
    NounClass(
        c.list("finalLetters"),
        rule(c.map("plural")),
        KartuliNounForm.entries.associateWith { rule(c.map("forms").map(it.id)) },
    )
}
private val knownStems: Map<String, String> = nouns.map("knownStems").mapValues { it.value as String }
private val adjectiveRules = SharedRules.adjectives
private val changingFinalLetter = adjectiveRules.string("changingFinalLetter")
private val adjectiveForms: Map<KartuliNounForm, FormRule> =
    KartuliNounForm.entries.associateWith { rule(adjectiveRules.map("forms").map(it.id)) }

private fun nounClass(word: String): NounClass? {
    if (word.isEmpty()) return null
    val last = word.last().toString()
    return classes.firstOrNull { last in it.finalLetters }
}

/**
 * A Latin word, brand or number with a Georgian ending after a hyphen: iPhone-ზე, 5-ში, 2026-ის.
 * ლათინური სიტყვა, ბრენდი ან რიცხვი ქართული დაბოლოებით დეფისის შემდეგ: iPhone-ზე, 5-ში, 2026-ის.
 */
public fun CharSequence.kartuliAttached(form: KartuliNounForm): String {
    val ending = attached.map("endings").string(form.id)
    return if (ending.isEmpty()) toString() else "$this$separator$ending"
}

/**
 * An adjective (or number word) in the form it takes before a noun in [form]. Only words ending in ი change
 * (დიდ ფაილში, დიდმა ფაილმა); other vowels never change (მწვანე ხეზე).
 * ზედსართავი (ან რიცხვითი სახელი) სახელის წინ [form] ფორმაში. იცვლება მხოლოდ ი-ზე დაბოლოებული
 * (დიდ ფაილში, დიდმა ფაილმა); სხვა ხმოვანი არასდროს (მწვანე ხეზე).
 */
public fun CharSequence.kartuliAdjective(form: KartuliNounForm): String {
    val text = toString()
    if (!text.endsWith(changingFinalLetter)) return text
    val rule = adjectiveForms.getValue(form)
    return (if (rule.base == "word") text else text.dropLast(1)) + rule.ending
}

/**
 * A noun, with optional adjectives before it, in any form.
 * არსებითი სახელი, სურვილისამებრ ზედსართავებით, ნებისმიერ ფორმაში.
 *
 * ```kotlin
 * KartuliNoun("ფაილი").form(KartuliNounForm.INSIDE)                           // "ფაილში"
 * KartuliNoun("ნოემბერი").form(KartuliNounForm.GENITIVE)                      // "ნოემბრის" (built-in stem)
 * KartuliNoun("ფაილი", adjectives = listOf("დიდი")).form(KartuliNounForm.INSIDE) // "დიდ ფაილში"
 * KartuliNoun("iPhone").form(KartuliNounForm.ON)                              // "iPhone-ზე"
 * ```
 *
 * @param word The nominative: ფაილი. / სახელობითი.
 * @param syncopatedStem The stem without a vowel, if the noun has one: ნოემბრ. Months are built in.
 *   ხმოვანდაკარგული ფუძე, თუ აქვს: ნოემბრ. თვეები ჩაშენებულია.
 * @param adjectives Adjectives before the noun, in the nominative: დიდი. / ზედსართავები სახელობითში.
 */
public class KartuliNoun(
    public val word: String,
    syncopatedStem: String? = null,
    public val adjectives: List<String> = emptyList(),
) {
    /** The stem without a vowel, given or built in: ნოემბრ. / ხმოვანდაკარგული ფუძე. */
    public val syncopatedStem: String? = syncopatedStem ?: knownStems[word]

    /**
     * The phrase in [form]; each adjective agrees.
     * ფრაზა [form] ფორმაში; ყოველი ზედსართავი ეთანხმება.
     */
    public fun form(form: KartuliNounForm): String {
        val noun = nounForm(form)
        if (adjectives.isEmpty()) return noun
        return (adjectives.map { it.kartuliAdjective(form) } + noun).joinToString(" ")
    }

    /**
     * The plural (-ები only); adjectives stay as they are.
     * მრავლობითი (მხოლოდ -ები); ზედსართავები უცვლელია.
     */
    public val plural: KartuliNoun
        get() {
            if (word.isEmpty()) return this
            val nounClass = nounClass(word)
            val plural = if (nounClass == null) word + separator + attached.string("plural") else apply(nounClass.plural)
            return KartuliNoun(plural, adjectives = adjectives)
        }

    private fun nounForm(form: KartuliNounForm): String {
        if (word.isEmpty()) return word
        // Not a Georgian vowel at the end (a brand, a number): attach with a hyphen.
        // ბოლოში ქართული ხმოვანი არ არის (ბრენდი, რიცხვი): დეფისით მიებმება.
        val nounClass = nounClass(word) ?: return word.kartuliAttached(form)
        return apply(nounClass.forms.getValue(form))
    }

    private fun apply(rule: FormRule): String = when (rule.base) {
        "word" -> word + rule.ending
        "stem" -> word.dropLast(1) + rule.ending
        else -> (syncopatedStem ?: word.dropLast(1)) + rule.ending
    }

    override fun equals(other: Any?): Boolean = other is KartuliNoun && other.word == word &&
        other.syncopatedStem == syncopatedStem && other.adjectives == adjectives

    override fun hashCode(): Int = (word.hashCode() * 31 + syncopatedStem.hashCode()) * 31 + adjectives.hashCode()

    override fun toString(): String = form(KartuliNounForm.NOMINATIVE)
}

/**
 * The number with [noun] in [form]; the noun stays singular. With [KartuliNumberStyle.WORDS] the number is in
 * words and agrees like an adjective.
 * რიცხვი [noun]-თან ერთად [form] ფორმაში; სახელი მხოლობითშია. [KartuliNumberStyle.WORDS]-ით რიცხვი
 * სიტყვებითაა და ზედსართავივით ეთანხმება.
 *
 * ```kotlin
 * 5.kartuliCounted(KartuliNoun("ფაილი"), KartuliNounForm.INSIDE)                          // "5 ფაილში"
 * 5.kartuliCounted(KartuliNoun("ფაილი"), KartuliNounForm.INSIDE, KartuliNumberStyle.WORDS) // "ხუთ ფაილში"
 * ```
 */
public fun Long.kartuliCounted(
    noun: KartuliNoun,
    form: KartuliNounForm = KartuliNounForm.NOMINATIVE,
    numbers: KartuliNumberStyle = KartuliNumberStyle.DIGITS,
): String {
    val nounForm = noun.form(form)
    val words = if (numbers == KartuliNumberStyle.WORDS) kartuliWords else null
    return if (words == null) "$this $nounForm" else "${words.kartuliAdjective(form)} $nounForm"
}

/**
 * The number with [noun] in [form]: `5.kartuliCounted(KartuliNoun("ფაილი"), KartuliNounForm.INSIDE)` is „5 ფაილში“.
 * რიცხვი [noun]-თან ერთად [form] ფორმაში.
 */
public fun Int.kartuliCounted(
    noun: KartuliNoun,
    form: KartuliNounForm = KartuliNounForm.NOMINATIVE,
    numbers: KartuliNumberStyle = KartuliNumberStyle.DIGITS,
): String = toLong().kartuliCounted(noun, form, numbers)

/**
 * Possible noun stems of the word form, for search: ფაილებში → ფაილ.
 * სიტყვის ფორმის შესაძლო ფუძეები ძებნისთვის: ფაილებში → ფაილ.
 */
public val CharSequence.kartuliNounStems: Set<String> get() = nounStems(toString(), georgianStemTables)
