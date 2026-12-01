// KartuliCore: normalization before comparing, storing or searching.
// KartuliCore: ნორმალიზაცია შედარებამდე, შენახვამდე ან ძებნამდე.

package com.lashasoft.kartulikit.core

/**
 * One normalization step.
 * ნორმალიზაციის ერთი ნაბიჯი.
 */
public enum class KartuliNormalizationOption {
    /** ᲗᲑᲘᲚᲘᲡᲘ → თბილისი */
    MTAVRULI_TO_MKHEDRULI,

    /** ႵႠႰႧႥႤႪႨ → ქართველი */
    KHUTSURI_TO_MKHEDRULI,

    /**
     * Removes U+200B, U+200C, U+200D, U+2060, U+FEFF, U+00AD.
     * შლის უხილავ სიმბოლოებს: U+200B, U+200C, U+200D, U+2060, U+FEFF, U+00AD.
     */
    REMOVE_INVISIBLES,

    /**
     * Runs of whitespace become one space; leading and trailing whitespace is removed.
     * ჰარების ჯგუფი ერთ ჰარად იქცევა; კიდეებზე ჰარები იშლება.
     */
    COLLAPSE_WHITESPACE;

    public companion object {
        /**
         * The default normalization: Mtavruli to Mkhedruli and no invisible characters.
         * ნაგულისხმევი ნორმალიზაცია: მთავრული მხედრულად და უხილავი სიმბოლოების გარეშე.
         */
        public val DEFAULT: Set<KartuliNormalizationOption> = setOf(MTAVRULI_TO_MKHEDRULI, REMOVE_INVISIBLES)
    }
}

/**
 * The text normalized before comparing, storing or searching it.
 * ნორმალიზებული ტექსტი შედარებამდე, შენახვამდე ან ძებნამდე.
 *
 * ```kotlin
 * "ᲗᲑᲘᲚᲘ​ᲡᲘ".kartuliNormalized() // "თბილისი"
 * "  საგზაო \n შემთხვევა ".kartuliNormalized(setOf(KartuliNormalizationOption.COLLAPSE_WHITESPACE))
 * // "საგზაო შემთხვევა"
 * ```
 */
public fun CharSequence.kartuliNormalized(
    options: Set<KartuliNormalizationOption> = KartuliNormalizationOption.DEFAULT,
): String {
    val codePoints = codePointList()
    return buildString { normalize(codePoints, options) }
}

private fun StringBuilder.normalize(codePoints: List<Int>, options: Set<KartuliNormalizationOption>) {
    var pendingSpace = false
    for (original in codePoints) {
        var codePoint = original
        if (KartuliNormalizationOption.REMOVE_INVISIBLES in options && codePoint in invisibles) continue
        val script = scriptOfCodePoint(codePoint)
        if ((script == KartuliScript.MTAVRULI && KartuliNormalizationOption.MTAVRULI_TO_MKHEDRULI in options) ||
            ((script == KartuliScript.ASOMTAVRULI || script == KartuliScript.NUSKHURI) &&
                KartuliNormalizationOption.KHUTSURI_TO_MKHEDRULI in options)
        ) {
            codePoint = convertCodePoint(codePoint, KartuliScript.MKHEDRULI)
        }
        if (KartuliNormalizationOption.COLLAPSE_WHITESPACE in options && isUnicodeWhitespace(codePoint)) {
            pendingSpace = isNotEmpty()
            continue
        }
        if (pendingSpace) {
            append(' ')
            pendingSpace = false
        }
        appendCodePoint(codePoint)
    }
}
