// KartuliTranslit: fixing text typed with the wrong keyboard layout (Georgian QWERTY).
// KartuliTranslit: არასწორ განლაგებაზე აკრეფილი ტექსტის გასწორება (ქართული QWERTY).

package com.lashasoft.kartulikit.translit

import com.lashasoft.kartulikit.core.map

/**
 * The direction of a keyboard layout fix.
 * კლავიატურის გასწორების მიმართულება.
 */
public enum class KartuliLayoutConversion {
    /**
     * Text typed on the Latin layout that was meant to be Georgian: `gamarjoba` → `გამარჯობა`.
     * ლათინურ განლაგებაზე აკრეფილი ქართული: `gamarjoba` → `გამარჯობა`.
     */
    LATIN_TO_GEORGIAN,

    /**
     * Text typed on the Georgian layout that was meant to be Latin: `ჰელლო` → `hello`.
     * ქართულ განლაგებაზე აკრეფილი ლათინური: `ჰელლო` → `hello`.
     */
    GEORGIAN_TO_LATIN,
}

/** The Georgian QWERTY layout (macOS and iOS). / ქართული QWERTY განლაგება (macOS და iOS). */
internal object KeyboardLayout {
    val unshifted: Map<Char, Char> = table("unshifted")
    val shifted: Map<Char, Char> = table("shifted")
    private val keyForLetter: Map<Char, Char> =
        (unshifted.entries + shifted.entries).associate { (key, letter) -> letter to key }

    private fun table(name: String): Map<Char, Char> =
        SharedRules.keyboardGeorgianQwerty.map(name).entries.associate { (key, letter) -> key[0] to (letter as String)[0] }

    fun georgian(key: Char): Char? {
        shifted[key]?.let { return it }
        unshifted[key]?.let { return it }
        // Shift + a key without its own shifted letter types the unshifted letter.
        // Shift + კლავიში, რომელსაც საკუთარი Shift-ასო არ აქვს, Shift-ის გარეშე ასოს კრეფს.
        val lower = key.lowercaseChar()
        return if (lower != key) unshifted[lower] else null
    }

    fun key(letter: Char): Char? = keyForLetter[letter]
}

/**
 * The text re-typed as if the other keyboard layout (Georgian QWERTY, the same on macOS and iOS) had been active.
 * Characters without a key in the layout (digits, punctuation, spaces) are unchanged.
 * This is a key-by-key mapping, not transliteration: `chemi` becomes `ცჰემი`.
 * ტექსტი ისე აკრეფილი, თითქოს მეორე განლაგება (ქართული QWERTY, ერთნაირი macOS-ზე და iOS-ზე) ყოფილიყო ჩართული.
 * სიმბოლოები, რომლებსაც განლაგებაში კლავიში არ აქვს (ციფრები, პუნქტუაცია, ჰარი), უცვლელია.
 * ეს კლავიშ-კლავიშ გადაყვანაა და არა ტრანსლიტერაცია: `chemi` ხდება `ცჰემი`.
 *
 * ```kotlin
 * "gamarjoba".kartuliKeyboardLayoutFixed(KartuliLayoutConversion.LATIN_TO_GEORGIAN)  // "გამარჯობა"
 * "saqarTvelo".kartuliKeyboardLayoutFixed(KartuliLayoutConversion.LATIN_TO_GEORGIAN) // "საქართველო"
 * "ჰელლო".kartuliKeyboardLayoutFixed(KartuliLayoutConversion.GEORGIAN_TO_LATIN)      // "hello"
 * ```
 */
public fun CharSequence.kartuliKeyboardLayoutFixed(conversion: KartuliLayoutConversion): String {
    val result = StringBuilder(length)
    for (character in this) {
        val mapped = when (conversion) {
            KartuliLayoutConversion.LATIN_TO_GEORGIAN -> KeyboardLayout.georgian(character)
            KartuliLayoutConversion.GEORGIAN_TO_LATIN -> KeyboardLayout.key(character)
        }
        result.append(mapped ?: character)
    }
    return result.toString()
}
