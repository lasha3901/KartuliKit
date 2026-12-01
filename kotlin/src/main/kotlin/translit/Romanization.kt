// KartuliTranslit: official romanization (National System 2002).
// KartuliTranslit: ოფიციალური რომანიზაცია (ეროვნული სისტემა 2002).
//
// The National System was adopted in February 2002 by the State Department of Geodesy and Cartography and the
// Institute of Linguistics, approved by Presidential Decree No. 109 (24 February 2011); BGN/PCGN use it since 2009.
// ეროვნული სისტემა მიღებულია 2002 წლის თებერვალში, დამტკიცებულია პრეზიდენტის №109 ბრძანებულებით
// (2011 წლის 24 თებერვალი); 2009-დან იყენებს BGN/PCGN-იც.

package com.lashasoft.kartulikit.translit

import com.lashasoft.kartulikit.core.KartuliScript
import com.lashasoft.kartulikit.core.convertCodePoint
import com.lashasoft.kartulikit.core.list
import com.lashasoft.kartulikit.core.map
import com.lashasoft.kartulikit.core.scriptOfCodePoint
import com.lashasoft.kartulikit.core.string

/**
 * Settings for [kartuliRomanized].
 * [kartuliRomanized]-ის პარამეტრები.
 *
 * @property ejectiveMark How ejective consonants (კ პ ტ ყ წ ჭ) are marked. / როგორ აღინიშნება მკვეთრები.
 */
public data class KartuliRomanization(val ejectiveMark: EjectiveMark = EjectiveMark.NONE) {
    /**
     * How ejective consonants (კ პ ტ ყ წ ჭ) are marked.
     * როგორ აღინიშნება მკვეთრი თანხმოვნები (კ პ ტ ყ წ ჭ).
     */
    public enum class EjectiveMark(internal val id: String) {
        /**
         * `k'`, `ts'` with an ASCII apostrophe (U+0027), as in the published standard.
         * `k'`, `ts'` ASCII აპოსტროფით (U+0027), როგორც გამოქვეყნებულ სტანდარტშია.
         */
        APOSTROPHE("apostrophe"),

        /**
         * `k’`, `ts’` with a typographic apostrophe (U+2019).
         * `k’`, `ts’` ტიპოგრაფიული აპოსტროფით (U+2019).
         */
        TYPOGRAPHIC_APOSTROPHE("typographicApostrophe"),

        /**
         * No mark: `კ` and `ქ` both become `k`. The KartuliKit default, as on signs and in URLs.
         * ნიშნის გარეშე: `კ` და `ქ` ორივე `k` ხდება. KartuliKit-ის ნაგულისხმევი, როგორც აბრებსა და URL-ებში.
         */
        NONE("none"),
    }

    /**
     * The romanization of one Mkhedruli letter (archaic letters included), or `null` if it is not in the table.
     * ერთი მხედრული ასოს (არქაულების ჩათვლით) რომანიზაცია, ან `null`, თუ ასო ცხრილში არ არის.
     *
     * ```kotlin
     * KartuliRomanization.NATIONAL.latin('ღ')                  // "gh"
     * KartuliRomanization.NATIONAL_WITH_APOSTROPHES.latin('წ') // "ts'"
     * KartuliRomanization.NATIONAL.latin('a')                  // null
     * ```
     */
    public fun latin(letter: Char): String? = latin(letter.code)

    internal fun latin(codePoint: Int): String? {
        val entry = entries[codePoint] ?: return null
        return if (entry.second) entry.first + marks.getValue(ejectiveMark.id) else entry.first
    }

    public companion object {
        /**
         * The National System (2002) without ejective marks. This is the default.
         * ეროვნული სისტემა (2002) მკვეთრების აღნიშვნის გარეშე. ნაგულისხმევი.
         */
        public val NATIONAL: KartuliRomanization = KartuliRomanization(EjectiveMark.NONE)

        /**
         * The National System (2002) as published, with apostrophes for ejectives.
         * ეროვნული სისტემა (2002), როგორც გამოქვეყნდა, მკვეთრებზე აპოსტროფით.
         */
        public val NATIONAL_WITH_APOSTROPHES: KartuliRomanization = KartuliRomanization(EjectiveMark.APOSTROPHE)

        private val marks: Map<String, String> =
            SharedRules.romanization.map("ejectiveMarks").mapValues { it.value as String }

        /** Code point → (Latin, is ejective). / code point → (ლათინური, მკვეთრია თუ არა). */
        private val entries: Map<Int, Pair<String, Boolean>> =
            (SharedRules.romanization.list<Map<String, Any?>>("letters") +
                SharedRules.romanization.list("archaic")).associate { entry ->
                entry.string("georgian").codePointAt(0) to Pair(entry.string("latin"), entry["ejective"] == true)
            }
    }
}

/**
 * The text romanized with the National System (2002). No Georgian letter remains: Mtavruli becomes uppercase
 * Latin, Khutsuri is read like Mkhedruli, other text is kept.
 * ტექსტის რომანიზაცია ეროვნული სისტემით (2002). ქართული ასო არ რჩება: მთავრული ხდება დიდი ლათინური,
 * ხუცური მხედრულივით იკითხება, სხვა ტექსტი რჩება.
 *
 * ```kotlin
 * "წყალტუბო".kartuliRomanized() // "tsqaltubo"
 * "წყალტუბო".kartuliRomanized(KartuliRomanization.NATIONAL_WITH_APOSTROPHES) // "ts'q'alt'ubo"
 * "ᲗᲑᲘᲚᲘᲡᲘ".kartuliRomanized() // "TBILISI"
 * ```
 */
public fun CharSequence.kartuliRomanized(romanization: KartuliRomanization = KartuliRomanization.NATIONAL): String {
    val result = StringBuilder(length)
    var i = 0
    while (i < length) {
        val codePoint = Character.codePointAt(this, i)
        i += Character.charCount(codePoint)
        val script = scriptOfCodePoint(codePoint)
        if (script == KartuliScript.MTAVRULI || script == KartuliScript.ASOMTAVRULI || script == KartuliScript.NUSKHURI) {
            // Khutsuri is read like Mkhedruli; Mtavruli becomes uppercase Latin.
            // ხუცური მხედრულივით იკითხება; მთავრული ხდება დიდი ლათინური.
            val value = romanization.latin(convertCodePoint(codePoint, KartuliScript.MKHEDRULI))
            if (value != null) {
                result.append(if (script == KartuliScript.MTAVRULI) value.uppercase() else value)
                continue
            }
        }
        val value = romanization.latin(codePoint)
        if (value != null) result.append(value) else result.appendCodePoint(codePoint)
    }
    return result.toString()
}
