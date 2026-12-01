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

package com.lashasoft.kartulikit.typography

import com.lashasoft.kartulikit.core.codePointList
import com.lashasoft.kartulikit.core.containsGeorgian
import com.lashasoft.kartulikit.core.graphemes
import com.lashasoft.kartulikit.core.isUnicodeWhitespace
import com.lashasoft.kartulikit.core.list
import com.lashasoft.kartulikit.core.string

/**
 * A typography issue: what is wrong, where, and what to write instead.
 * ტიპოგრაფიული შეცდომა: რა არის არასწორი, სად და რა უნდა ეწეროს.
 *
 * @property kind What is wrong. / რა არის არასწორი.
 * @property offset Offset in user-perceived characters (grapheme clusters). / პოზიცია ხილულ სიმბოლოებში.
 * @property found The character found. / ნაპოვნი სიმბოლო.
 * @property suggestion What to write instead; `null` when there is no automatic fix.
 *   რა უნდა ეწეროს; `null`, როცა ავტომატური გასწორება არ არის.
 */
public data class KartuliTypographyIssue(
    val kind: Kind,
    val offset: Int,
    val found: String,
    val suggestion: String?,
) {
    /** What is wrong. / რა არის არასწორი. */
    public enum class Kind {
        /** "…", “…” or «…» around Georgian text. / არაქართული ბრჭყალები ქართული ტექსტის გარშემო. */
        NON_GEORGIAN_QUOTES,

        /** A quote without its pair. / ბრჭყალი წყვილის გარეშე. */
        UNBALANCED_QUOTE,
    }
}

/**
 * A fix [kartuliTypographyFixed] can make.
 * გასწორება, რასაც [kartuliTypographyFixed] აკეთებს.
 */
public enum class KartuliTypographyOption {
    /** "…", “…”, «…» → „…“ */
    QUOTES;

    public companion object {
        /** The default fixes: quotes. / ნაგულისხმევი გასწორებები: ბრჭყალები. */
        public val DEFAULT: Set<KartuliTypographyOption> = setOf(QUOTES)
    }
}

private val quotes = SharedRules.quotes
private val openQuote = quotes.string("open")
private val closeQuote = quotes.string("close")
private val replaced: List<Map<String, Any?>> = quotes.list("replaced")
private val opening: Map<String, String> = replaced.associate { it.string("open") to it.string("name") }
private val closing: Map<String, String> = replaced.associate { it.string("close") to it.string("name") }
private const val GEORGIAN = "georgian"

private class Scan(val issues: List<KartuliTypographyIssue>, val replacements: Map<Int, String>)

private fun scan(characters: List<String>): Scan {
    val issues = ArrayList<KartuliTypographyIssue>()
    val replacements = HashMap<Int, String>()
    val stack = ArrayList<Pair<String, Int>>() // style, offset / სტილი, პოზიცია
    fun unbalanced(offset: Int) {
        issues.add(KartuliTypographyIssue(KartuliTypographyIssue.Kind.UNBALANCED_QUOTE, offset, characters[offset], null))
    }
    fun close(open: Int, offset: Int) {
        if (!characters.subList(open + 1, offset).joinToString("").containsGeorgian) return
        replacements[open] = openQuote
        replacements[offset] = closeQuote
        val kind = KartuliTypographyIssue.Kind.NON_GEORGIAN_QUOTES
        issues.add(KartuliTypographyIssue(kind, open, characters[open], openQuote))
        issues.add(KartuliTypographyIssue(kind, offset, characters[offset], closeQuote))
    }
    for ((offset, character) in characters.withIndex()) {
        val top = stack.lastOrNull()
        when {
            character == openQuote -> stack.add(GEORGIAN to offset)
            // “ closes „, otherwise it opens “…”. / “ ხურავს „-ს, სხვა შემთხვევაში ხსნის “…”-ს.
            character == closeQuote && top?.first == GEORGIAN -> stack.removeAt(stack.size - 1)
            closing[character] != null && top?.first == closing[character] -> close(stack.removeAt(stack.size - 1).second, offset)
            character in opening -> stack.add(opening.getValue(character) to offset)
            character in closing -> unbalanced(offset)
        }
    }
    for ((_, offset) in stack) unbalanced(offset)
    issues.sortBy { it.offset }
    return Scan(issues, replacements)
}

/**
 * The text in Georgian quotes: „text“.
 * ტექსტი ქართულ ბრჭყალებში: „text“.
 */
public fun CharSequence.kartuliQuoted(): String = openQuote + this + closeQuote

/**
 * The typography issues of the text. Unbalanced quotes are reported only in text with Georgian letters.
 * ტექსტის ტიპოგრაფიული შეცდომები. წყვილის გარეშე ბრჭყალი მხოლოდ ქართულ ტექსტში ჩანს.
 *
 * ```kotlin
 * "ფილმი \"მამა\"".kartuliTypographyIssues // two NON_GEORGIAN_QUOTES issues, offsets 6 and 11
 * ```
 */
public val CharSequence.kartuliTypographyIssues: List<KartuliTypographyIssue>
    get() {
        val issues = scan(graphemes()).issues
        return if (containsGeorgian) issues else issues.filter { it.kind != KartuliTypographyIssue.Kind.UNBALANCED_QUOTE }
    }

/**
 * The text with its Georgian typography fixed: "…", “…” and «…» around Georgian text become „…“.
 * Dashes and spacing are never changed.
 * ტექსტი გასწორებული ქართული ტიპოგრაფიით: "…", “…” და «…» ქართული ტექსტის გარშემო ხდება „…“.
 * ტირე და ჰარები არასდროს იცვლება.
 *
 * ```kotlin
 * "ფილმი \"მამა\"".kartuliTypographyFixed() // "ფილმი „მამა“"
 * ```
 */
public fun CharSequence.kartuliTypographyFixed(
    options: Set<KartuliTypographyOption> = KartuliTypographyOption.DEFAULT,
): String {
    if (KartuliTypographyOption.QUOTES !in options) return toString()
    val characters = graphemes()
    val replacements = scan(characters).replacements
    return characters.withIndex().joinToString("") { (offset, character) -> replacements[offset] ?: character }
}

private fun isLetterOrNumber(codePoint: Int): Boolean = Character.isAlphabetic(codePoint) ||
    when (Character.getType(codePoint).toByte()) {
        Character.DECIMAL_DIGIT_NUMBER, Character.LETTER_NUMBER, Character.OTHER_NUMBER -> true
        else -> false
    }

/**
 * The number of words in the text, counted as in English: a hyphen joins, a number is one word,
 * punctuation and signs are not words.
 * ტექსტის სიტყვების რაოდენობა, როგორც ინგლისურში: დეფისი აერთებს, რიცხვი ერთი სიტყვაა,
 * პუნქტუაცია და ნიშნები სიტყვა არაა.
 *
 * ```kotlin
 * "iPhone-ის ეკრანი 6.1 დიუმია".kartuliWordCount // 4
 * ```
 */
public val CharSequence.kartuliWordCount: Int
    get() {
        var count = 0
        var inWord = false
        var counted = false
        for (codePoint in codePointList()) {
            if (isUnicodeWhitespace(codePoint)) {
                inWord = false
                counted = false
                continue
            }
            inWord = true
            if (!counted && isLetterOrNumber(codePoint)) {
                count++
                counted = true
            }
        }
        return count
    }
