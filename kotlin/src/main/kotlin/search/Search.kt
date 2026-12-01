// KartuliSearch: search Georgian text however the query is typed: თბილისი, ᲗᲑᲘᲚᲘᲡᲘ, tbilisi, Tbilisi typed on
// the wrong layout, with typos and in other noun forms (თბილისში).
// KartuliSearch: ქართული ტექსტის ძებნა, როგორც არ უნდა აიკრიფოს მოთხოვნა.
//
// A key is lowercase Latin: Georgian is romanized with the National System without apostrophes. So aspirate and
// ejective pairs are equal in search (თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ): without a dictionary we cannot tell which one
// the user meant, so both match (Lasha, 2026-11-29).
// გასაღები lowercase ლათინურია. ამიტომ ძებნაში თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ: ლექსიკონის გარეშე ვერ გავიგებთ,
// რომელი იგულისხმა მომხმარებელმა, ამიტომ ორივე ემთხვევა.

package com.lashasoft.kartulikit.search

import com.lashasoft.kartulikit.core.KartuliNormalizationOption
import com.lashasoft.kartulikit.core.codePointList
import com.lashasoft.kartulikit.core.double
import com.lashasoft.kartulikit.core.graphemes
import com.lashasoft.kartulikit.core.int
import com.lashasoft.kartulikit.core.isGeorgianLetter
import com.lashasoft.kartulikit.core.kartuliNormalized
import com.lashasoft.kartulikit.core.list
import com.lashasoft.kartulikit.core.map
import com.lashasoft.kartulikit.grammar.StemTables
import com.lashasoft.kartulikit.grammar.nounStems
import com.lashasoft.kartulikit.grammar.unsyncopatedStems
import com.lashasoft.kartulikit.translit.kartuliRomanized

private val queryLetters = SharedRules.queryLetters
private val scoring = SharedRules.scoring

@Suppress("UNCHECKED_CAST")
private val digraphs: Map<String, List<String>> = queryLetters.map("digraphs") as Map<String, List<String>>

@Suppress("UNCHECKED_CAST")
private val singles: Map<String, List<String>> = queryLetters.map("singles") as Map<String, List<String>>
private val maxVariants = queryLetters.int("maxVariants")
private val exact = scoring.double("exact")
private val prefixScore = scoring.double("prefix")
private val wordFormScore = scoring.double("wordForm")

private val keyNormalization = setOf(
    KartuliNormalizationOption.MTAVRULI_TO_MKHEDRULI,
    KartuliNormalizationOption.KHUTSURI_TO_MKHEDRULI,
    KartuliNormalizationOption.REMOVE_INVISIBLES,
)

private fun textKey(word: String): String = word.kartuliNormalized(keyNormalization).kartuliRomanized().lowercase()

private fun isLetterOrNumber(codePoint: Int): Boolean = Character.isAlphabetic(codePoint) ||
    when (Character.getType(codePoint).toByte()) {
        Character.DECIMAL_DIGIT_NUMBER, Character.LETTER_NUMBER, Character.OTHER_NUMBER -> true
        else -> false
    }

private fun words(text: String): List<String> {
    val result = ArrayList<String>()
    val word = StringBuilder()
    for (character in text.kartuliNormalized(setOf(KartuliNormalizationOption.REMOVE_INVISIBLES)).graphemes()) {
        if (isLetterOrNumber(Character.codePointAt(character, 0))) {
            word.append(character)
            continue
        }
        if (word.isNotEmpty()) result.add(word.toString())
        word.setLength(0)
    }
    if (word.isNotEmpty()) result.add(word.toString())
    return result
}

/** The keys a query word may mean (at most maxVariants). / გასაღებები, რასაც მოთხოვნის სიტყვა შეიძლება ნიშნავდეს. */
private fun queryKeys(word: String): List<String> {
    val characters = word.graphemes()
    val fragments = ArrayList<List<String>>()
    var index = 0
    while (index < characters.size) {
        val character = characters[index]
        index++
        if (character == "'" || character == "’") continue
        if (character.length == 1 && character[0].isGeorgianLetter) {
            fragments.add(listOf(textKey(character)))
            continue
        }
        if (index < characters.size) {
            val pair = digraphs[(character + characters[index]).lowercase()]
            if (pair != null) {
                fragments.add(pair)
                index++
                continue
            }
        }
        fragments.add(singles[character] ?: singles[character.lowercase()] ?: listOf(character.lowercase()))
    }
    var keys = listOf("")
    for (options in fragments) {
        val next = ArrayList<String>()
        for (key in keys) for (option in options) if (next.size < maxVariants) next.add(key + option)
        keys = next
    }
    return keys.distinct()
}

/** Letters of a romanized key: a digraph (sh, kh ...) is one letter. / რომანიზებული გასაღების ასოები. */
private fun letterCount(key: String): Int {
    var count = 0
    var index = 0
    while (index < key.length) {
        index += if (index + 1 < key.length && digraphs.containsKey(key.substring(index, index + 2))) 2 else 1
        count++
    }
    return count
}

private val stemTables: StemTables by lazy {
    val rules = com.lashasoft.kartulikit.grammar.SharedRules.nounStems
    StemTables(
        endings = rules.list<String>("formEndings").map(::textKey),
        pluralMarker = textKey(rules["pluralMarker"] as String),
        finalVowels = rules.list<String>("droppedFinalVowels").map(::textKey),
        unsyncopated = unsyncopatedStems.entries.associate { (k, v) -> textKey(k) to textKey(v) },
        length = ::letterCount,
    )
}

private fun stemsOfKey(key: String) = nounStems(key, stemTables)

/** Damerau-Levenshtein distance (optimal string alignment), or `limit + 1` above [limit]. / შეცდომების რაოდენობა. */
private fun distance(a: List<Int>, b: List<Int>, limit: Int): Int {
    if (a == b) return 0
    if (Math.abs(a.size - b.size) > limit) return limit + 1
    if (a.isEmpty()) return b.size
    if (b.isEmpty()) return a.size
    var previous2 = IntArray(b.size + 1)
    var previous = IntArray(b.size + 1) { it }
    var current = IntArray(b.size + 1)
    for (i in 1..a.size) {
        current[0] = i
        var rowMin = i
        for (j in 1..b.size) {
            val cost = if (a[i - 1] == b[j - 1]) 0 else 1
            var value = minOf(previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost)
            if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) value = minOf(value, previous2[j - 2] + 1)
            current[j] = value
            rowMin = minOf(rowMin, value)
        }
        if (rowMin > limit) return limit + 1
        val oldest = previous2
        previous2 = previous
        previous = current
        current = oldest
    }
    return previous[b.size]
}

/**
 * Search with options. `KartuliSearch()` uses the defaults: prefix on, automatic typos, noun forms on.
 * ძებნა პარამეტრებით. `KartuliSearch()` ნაგულისხმევს იყენებს: prefix, ავტომატური შეცდომები, სახელის ფორმები.
 *
 * ```kotlin
 * val search = KartuliSearch()
 * search.matches("tbilisi", "თბილისი") // true
 * search.score("tbil", "თბილისი")       // 0.9
 * search.key("ᲗᲑᲘᲚᲘᲡᲘ, ქუთაისი")         // "tbilisi kutaisi"
 * ```
 */
public class KartuliSearch(public val options: Options = Options()) {
    /**
     * How many typos are forgiven.
     * რამდენი შეცდომა ეპატიება.
     */
    public sealed class TypoTolerance {
        /** Exact (or prefix) only. / მხოლოდ ზუსტი (ან prefix). */
        public object None : TypoTolerance()

        /**
         * By word length: 1-3 letters 0, 4-7 letters 1, 8 or more 2. The default.
         * სიტყვის სიგრძით: 1-3 ასო - 0, 4-7 ასო - 1, 8+ - 2. ნაგულისხმევი.
         */
        public object Automatic : TypoTolerance()

        /** At most [value]. / მაქსიმუმ [value]. */
        public data class Maximum(val value: Int) : TypoTolerance()

        internal fun limit(length: Int): Int = when (this) {
            None -> 0
            Automatic -> scoring.list<Map<String, Any?>>("automaticTypos")
                .firstOrNull { length >= (it["minLength"] as Number).toInt() }?.let { (it["typos"] as Number).toInt() } ?: 0
            is Maximum -> maxOf(0, value)
        }
    }

    /**
     * Search options.
     * ძებნის პარამეტრები.
     *
     * @property matchesPrefix A query word may match the start of a text word ("tbil" → თბილისი). Default `true`.
     *   მოთხოვნის სიტყვა ტექსტის სიტყვის დასაწყისს ემთხვევა. ნაგულისხმევად `true`.
     * @property typoTolerance How many typos are forgiven. Default [TypoTolerance.Automatic].
     *   რამდენი შეცდომა ეპატიება. ნაგულისხმევად [TypoTolerance.Automatic].
     * @property matchesWordForms Another form of a noun matches (თბილისში → თბილისი). Default `true`.
     *   სახელის სხვა ფორმა ემთხვევა. ნაგულისხმევად `true`.
     */
    public data class Options(
        val matchesPrefix: Boolean = true,
        val typoTolerance: TypoTolerance = TypoTolerance.Automatic,
        val matchesWordForms: Boolean = true,
    )

    /**
     * The search key of [text], to store in a database index: words romanized, lowercase, one space between.
     * [text]-ის საძიებო გასაღები ბაზის ინდექსისთვის: სიტყვები რომანიზებული, lowercase, ერთი ჰარით.
     */
    public fun key(text: CharSequence): String = words(text.toString()).joinToString(" ") { textKey(it) }

    /**
     * Whether [query] matches [text].
     * ემთხვევა თუ არა [query] [text]-ს.
     */
    public fun matches(query: CharSequence, text: CharSequence): Boolean = score(query, text) != null

    /**
     * The score of [query] in [text] (0...1): 1 exact, 0.9 prefix, 0.85 another noun form, lower with typos;
     * every query word must match, and the result is their average. `null` for no match.
     * [query]-ს ქულა [text]-ში (0...1): 1 ზუსტი, 0.9 prefix, 0.85 სახელის სხვა ფორმა, შეცდომებით ნაკლები;
     * მოთხოვნის ყველა სიტყვა უნდა დაემთხვეს, შედეგი საშუალოა. `null`, თუ არ ემთხვევა.
     */
    public fun score(query: CharSequence, text: CharSequence): Double? {
        // Apostrophes (ejective marks) are dropped, so "ts'q'alt'ubo" stays one word.
        // აპოსტროფები იშლება, რომ "ts'q'alt'ubo" ერთ სიტყვად დარჩეს.
        val queryWords = words(query.toString().replace("'", "").replace("’", ""))
        if (queryWords.isEmpty()) return exact
        val textKeys = words(text.toString()).map { textKey(it) }
        if (textKeys.isEmpty()) return null
        val textCodes = textKeys.map { it.codePointList() }
        val textStems = if (options.matchesWordForms) textKeys.map { stemsOfKey(it) } else emptyList()
        var total = 0.0
        for (word in queryWords) {
            val keys = queryKeys(word)
            val variants = keys.map { it.codePointList() }
            val limit = options.typoTolerance.limit(word.graphemes().size)
            var best: Double? = null
            for (textKey in textCodes) {
                for (variant in variants) {
                    val value = wordScore(variant, textKey, limit)
                    if (value != null && value > (best ?: -1.0)) best = value
                }
            }
            if (options.matchesWordForms && (best ?: 0.0) < wordFormScore) {
                // Another form of the same noun (S1-S4). / იმავე სახელის სხვა ფორმა.
                val queryStems = keys.flatMapTo(HashSet()) { stemsOfKey(it) }
                if (textStems.any { stems -> stems.any { it in queryStems } }) best = wordFormScore
            }
            total += best ?: return null
        }
        return total / queryWords.size
    }

    private fun wordScore(query: List<Int>, text: List<Int>, limit: Int): Double? {
        val startsWith = query.size <= text.size && query.indices.all { query[it] == text[it] }
        if (startsWith && query.size == text.size) return exact
        if (options.matchesPrefix && startsWith) return prefixScore
        if (limit <= 0) return null
        val full = distance(query, text, limit)
        val typo = scoring.map("typo")
        if (full <= limit) return typo.double("base") - typo.double("step") * full
        if (options.matchesPrefix && text.size > query.size) {
            // A typo inside a prefix: compare with text prefixes of about the same length.
            // შეცდომა prefix-ში: შედარება ტექსტის თითქმის იმავე სიგრძის დასაწყისებთან.
            var best = limit + 1
            val high = minOf(text.size, query.size + limit)
            for (length in maxOf(1, query.size - limit)..high) best = minOf(best, distance(query, text.subList(0, length), limit))
            val inPrefix = scoring.map("typoInPrefix")
            if (best <= limit) return inPrefix.double("base") - inPrefix.double("step") * best
        }
        return null
    }
}

private val defaultSearch = KartuliSearch()

/**
 * Whether [query] matches this text with the default [KartuliSearch].
 * ემთხვევა თუ არა [query] ამ ტექსტს ნაგულისხმევი [KartuliSearch]-ით.
 *
 * ```kotlin
 * "საგზაო შემთხვევა".kartuliMatches("sagzao") // true
 * "თბილისი".kartuliMatches("tbilisshi")       // true
 * ```
 */
public fun CharSequence.kartuliMatches(query: CharSequence): Boolean = defaultSearch.matches(query, this)

/**
 * The elements that match [query], best first; equal scores keep their order. [by] gives an element's text.
 * [query]-ს შესაბამისი ელემენტები, საუკეთესო პირველი; თანაბარი ქულისას რიგი რჩება. [by] ელემენტის ტექსტს იძლევა.
 *
 * ```kotlin
 * cities.kartuliSearch("tbilisi") { it.name }
 * ```
 */
public fun <T> Iterable<T>.kartuliSearch(
    query: CharSequence,
    using: KartuliSearch = defaultSearch,
    by: (T) -> CharSequence,
): List<T> = withIndex()
    .mapNotNull { (offset, element) -> using.score(query, by(element))?.let { Triple(offset, element, it) } }
    .sortedWith(compareByDescending<Triple<Int, T, Double>> { it.third }.thenBy { it.first })
    .map { it.second }

/**
 * The texts that match [query], best first; equal scores keep their order.
 * [query]-ს შესაბამისი ტექსტები, საუკეთესო პირველი; თანაბარი ქულისას რიგი რჩება.
 *
 * ```kotlin
 * listOf("თბილისი", "ქუთაისი", "წყალტუბო").kartuliSearch("wyaltubo") // ["წყალტუბო"]
 * ```
 */
@JvmName("kartuliSearchTexts")
public fun <T : CharSequence> Iterable<T>.kartuliSearch(
    query: CharSequence,
    using: KartuliSearch = defaultSearch,
): List<T> = kartuliSearch(query, using) { it }
