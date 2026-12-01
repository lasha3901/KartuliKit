// KartuliNumbers: numbers in Georgian words (vigesimal), ordinals, alphabetic numerals.
// KartuliNumbers: რიცხვები ქართული სიტყვებით (ოცობითი), რიგობითი, ანბანური რიცხვები.
//
// Georgian counts in twenties below 100: 21 = ოც-და-ერთი (20 + 1), 99 = ოთხმოც-და-ცხრამეტი (4·20 + 19).
// Before a following number the final ი is dropped: ასი → ას ერთი, ათასი → ათას ცხრაას...
// ქართული 100-მდე ოცობით ითვლის. მომდევნო რიცხვის წინ ბოლო ი იკვეცება: ასი → ას ერთი.

package com.lashasoft.kartulikit.numbers

import com.lashasoft.kartulikit.core.KartuliScript
import com.lashasoft.kartulikit.core.convertCodePoint
import com.lashasoft.kartulikit.core.list
import com.lashasoft.kartulikit.core.map
import com.lashasoft.kartulikit.core.string

private val cardinal = SharedRules.cardinal
private val basic: List<String> = cardinal.list("basic")
private val twentiesStems: List<String> = cardinal.list("twentiesStems")
private val hundredsStems: List<String> = cardinal.list("hundredsStems")
private val scales: List<Pair<Long, String>> =
    cardinal.list<Map<String, Any?>>("scales").map { (it["value"] as Number).toLong() to it.string("stem") }
private val round = cardinal.string("roundEnding")
private val twentiesJoiner = cardinal.string("twentiesJoiner")
internal val minusWord: String = cardinal.string("minus")
private val ordinalOne = cardinal.map("ordinal").string("one")
private val ordinalPrefix = cardinal.map("ordinal").string("prefix")
private val ordinalSuffix = cardinal.map("ordinal").string("suffix")
private val maximum = (cardinal["maximum"] as Number).toLong()

/**
 * The numbers that have words: -999 999 999 999 999 ... 999 999 999 999 999.
 * რიცხვები, რომლებსაც სიტყვები აქვს.
 */
public val kartuliWordsRange: LongRange = -maximum..maximum

/**
 * How a number is written next to a noun.
 * როგორ იწერება რიცხვი სახელთან.
 */
public enum class KartuliNumberStyle {
    /** „5 ფაილში“ */
    DIGITS,

    /** „ხუთ ფაილში“ */
    WORDS,
}

private fun words(n: Long): String {
    if (n < 1000) return belowThousand(n.toInt())
    for ((value, stem) in scales) {
        if (n < value) continue
        val count = n / value
        val rest = n % value
        // "ათასი", "მილიონი" for one; "ორი ათასი" otherwise. / ერთისთვის „ათასი“; სხვა შემთხვევაში „ორი ათასი“.
        val head = if (count == 1L) stem else "${words(count)} $stem"
        return if (rest == 0L) head + round else "$head ${words(rest)}"
    }
    error("unreachable")
}

private fun belowThousand(n: Int): String {
    if (n < 100) return belowHundred(n)
    val stem = hundredsStems[n / 100 - 1]
    val rest = n % 100
    return if (rest == 0) stem + round else "$stem ${belowHundred(rest)}"
}

private fun belowHundred(n: Int): String {
    if (n < 20) return basic[n]
    val stem = twentiesStems[n / 20 - 1]
    val rest = n % 20
    return if (rest == 0) stem + round else stem + twentiesJoiner + basic[rest]
}

/**
 * The number in Georgian words, or `null` outside [kartuliWordsRange].
 * რიცხვი ქართული სიტყვებით, ან `null` [kartuliWordsRange]-ის გარეთ.
 *
 * ```kotlin
 * 21L.kartuliWords   // "ოცდაერთი"
 * 1985L.kartuliWords // "ათას ცხრაას ოთხმოცდახუთი"
 * (-5L).kartuliWords // "მინუს ხუთი"
 * ```
 */
public val Long.kartuliWords: String?
    get() = when {
        this !in kartuliWordsRange -> null
        this < 0 -> "$minusWord ${words(-this)}"
        else -> words(this)
    }

/**
 * The number in Georgian words: `21.kartuliWords` is „ოცდაერთი“.
 * რიცხვი ქართული სიტყვებით: `21.kartuliWords` არის „ოცდაერთი“.
 */
public val Int.kartuliWords: String get() = toLong().kartuliWords!!

// Ordinals: only the last word changes; a round number is მე + stem + ე; after a twenties stem with და,
// 1 is მეერთე (ოცდამეერთე), otherwise პირველი (ას პირველი); a multiple of a thousand above one is
// მე + the full multiplier + stem + ე (მეორიათასე).
// რიგობითი: იცვლება მხოლოდ ბოლო სიტყვა; მრგვალი: მე + ფუძე + ე; ოცეულის შემდეგ 1 არის მეერთე,
// სხვაგან პირველი; ათასის ჯერადი (ერთზე მეტი): მე + სრული მამრავლი + ფუძე + ე.
private fun ordinal(n: Long): String {
    if (n == 1L) return ordinalOne
    for ((value, stem) in scales) {
        if (n < value) continue
        val count = n / value
        val rest = n % value
        if (rest == 0L) return ordinalPrefix + (if (count == 1L) "" else words(count)) + stem + ordinalSuffix
        val head = if (count == 1L) stem else "${words(count)} $stem"
        return "$head ${ordinal(rest)}"
    }
    val small = n.toInt()
    if (small >= 100) {
        val stem = hundredsStems[small / 100 - 1]
        val rest = small % 100
        return if (rest == 0) ordinalPrefix + stem + ordinalSuffix else "$stem ${ordinal(rest.toLong())}"
    }
    if (small >= 20) {
        val stem = twentiesStems[small / 20 - 1]
        val rest = small % 20
        return if (rest == 0) ordinalPrefix + stem + ordinalSuffix else stem + twentiesJoiner + simpleOrdinal(rest)
    }
    return simpleOrdinal(small)
}

private fun simpleOrdinal(n: Int): String {
    // Drop the final vowel: ორი → ორ, რვა → რვ, ცხრა → ცხრ. / ბოლო ხმოვანი იკვეცება.
    val word = basic[n]
    val stem = if (word.endsWith("ი") || word.endsWith("ა")) word.dropLast(1) else word
    return ordinalPrefix + stem + ordinalSuffix
}

/**
 * The number as an ordinal in Georgian words, or `null` for 0, negative numbers and numbers above the maximum.
 * რიცხვი რიგობითად, ქართული სიტყვებით, ან `null` 0-ისთვის, უარყოფითისთვის და მაქსიმუმზე მეტისთვის.
 *
 * ```kotlin
 * 2.kartuliOrdinalWords    // "მეორე"
 * 21.kartuliOrdinalWords   // "ოცდამეერთე"
 * 101.kartuliOrdinalWords  // "ას პირველი"
 * 2000.kartuliOrdinalWords // "მეორიათასე"
 * ```
 */
public val Long.kartuliOrdinalWords: String?
    get() = if (this < 1 || this > maximum) null else ordinal(this)

/**
 * The number as an ordinal in Georgian words, or `null` for 0 and negative numbers.
 * რიცხვი რიგობითად, ქართული სიტყვებით, ან `null` 0-ისთვის და უარყოფითისთვის.
 */
public val Int.kartuliOrdinalWords: String? get() = toLong().kartuliOrdinalWords

/**
 * The number as a short written ordinal: 1-ლი, მე-2, 21-ე, 101-ე; `null` like [kartuliOrdinalWords].
 * რიცხვი მოკლე რიგობითი ფორმით: 1-ლი, მე-2, 21-ე, 101-ე; `null`, როგორც [kartuliOrdinalWords]-ში.
 */
public val Long.kartuliOrdinalShort: String?
    get() {
        val text = kartuliOrdinalWords ?: return null
        if (this == 1L) return "1-ლი"
        return if (text.startsWith(ordinalPrefix)) "$ordinalPrefix-$this" else "$this-$ordinalSuffix"
    }

/**
 * The number as a short written ordinal: 1-ლი, მე-2, 21-ე, 101-ე; `null` for 0 and negative numbers.
 * რიცხვი მოკლე რიგობითი ფორმით: 1-ლი, მე-2, 21-ე, 101-ე; `null` 0-ისთვის და უარყოფითისთვის.
 */
public val Int.kartuliOrdinalShort: String? get() = toLong().kartuliOrdinalShort

/**
 * The script of alphabetic numerals.
 * ანბანური რიცხვების დამწერლობა.
 */
public enum class KartuliAlphabeticNumeralScript {
    /** ცკვ (default / ნაგულისხმევი) */
    MKHEDRULI,

    /** ႺႩႥ */
    ASOMTAVRULI,
}

private val alphabetic = SharedRules.alphabeticNumerals
private val alphabeticRange: List<Number> = alphabetic.list("range")
private val alphabeticTables: List<List<String>> =
    listOf("thousands", "hundreds", "tens", "units").map { alphabetic.list(it) }

/**
 * The number in old Georgian alphabetic numerals (1 ... 10 000, no karagma), or `null` outside that range.
 * რიცხვი ძველი ქართული ანბანური რიცხვებით (1 ... 10 000, ქარაგმის გარეშე), ან `null` დიაპაზონს გარეთ.
 *
 * ```kotlin
 * 2026.kartuliAlphabeticNumeral() // "ცკვ"
 * 2026.kartuliAlphabeticNumeral(KartuliAlphabeticNumeralScript.ASOMTAVRULI) // "ႺႩႥ"
 * ```
 */
public fun Long.kartuliAlphabeticNumeral(
    script: KartuliAlphabeticNumeralScript = KartuliAlphabeticNumeralScript.MKHEDRULI,
): String? {
    if (this < alphabeticRange[0].toLong() || this > alphabeticRange[1].toLong()) return null
    val value = toInt()
    val text = if (value == 10_000) {
        alphabetic.string("tenThousand")
    } else {
        val digits = listOf(value / 1000 % 10, value / 100 % 10, value / 10 % 10, value % 10)
        digits.withIndex().joinToString("") { (i, digit) -> if (digit > 0) alphabeticTables[i][digit - 1] else "" }
    }
    if (script == KartuliAlphabeticNumeralScript.MKHEDRULI) return text
    val result = StringBuilder()
    for (c in text) result.appendCodePoint(convertCodePoint(c.code, KartuliScript.ASOMTAVRULI))
    return result.toString()
}

/**
 * The number in old Georgian alphabetic numerals (1 ... 10 000, no karagma), or `null` outside that range.
 * რიცხვი ძველი ქართული ანბანური რიცხვებით (1 ... 10 000, ქარაგმის გარეშე), ან `null` დიაპაზონს გარეთ.
 */
public fun Int.kartuliAlphabeticNumeral(
    script: KartuliAlphabeticNumeralScript = KartuliAlphabeticNumeralScript.MKHEDRULI,
): String? = toLong().kartuliAlphabeticNumeral(script)
