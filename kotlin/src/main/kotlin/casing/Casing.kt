// KartuliCasing: case conversion with control over Georgian letters.
// KartuliCasing: რეგისტრის გადაყვანა ქართული ასოების კონტროლით.
//
// Since Unicode 11, `"ქართული".uppercase()` returns Mtavruli ("ᲥᲐᲠᲗᲣᲚᲘ"). Mtavruli is used for whole words or
// phrases to emphasize them (headings), so uppercasing to Mtavruli is the default. Some fonts lack Mtavruli, and
// some UI uppercases labels on its own; `PRESERVE` keeps Mkhedruli for those cases. Georgian letters are converted
// here, not by the platform, so the result is the same on old Android versions (before Unicode 11) too.
//
// Unicode 11-დან `"ქართული".uppercase()` მთავრულს აბრუნებს ("ᲥᲐᲠᲗᲣᲚᲘ"). მთავრულით მთლიანი სიტყვა ან ფრაზა
// იწერება გამოსაკვეთად (სათაურები), ამიტომ ნაგულისხმევად uppercase მთავრულს იძლევა. ზოგ შრიფტს მთავრული არ აქვს
// და ზოგი UI წარწერებს თავად ადიდებს; ასეთ დროს `PRESERVE` მხედრულს ტოვებს. ქართულ ასოებს აქ ვცვლით და არა
// პლატფორმა, ამიტომ შედეგი ძველ Android-ზეც (Unicode 11-მდე) იგივეა.

package com.lashasoft.kartulikit.casing

import com.lashasoft.kartulikit.core.KartuliScript
import com.lashasoft.kartulikit.core.convertCodePoint
import com.lashasoft.kartulikit.core.scriptOfCodePoint

/**
 * What uppercasing does with Mkhedruli.
 * რას აკეთებს uppercase მხედრულთან.
 */
public enum class KartuliUppercasing {
    /** Mkhedruli becomes Mtavruli (default): ᲗᲑᲘᲚᲘᲡᲘ. / მხედრული ხდება მთავრული (ნაგულისხმევი). */
    MTAVRULI,

    /** Mkhedruli stays: თბილისი. / მხედრული რჩება. */
    PRESERVE,
}

/**
 * The text uppercased. Latin is always uppercased; Mkhedruli becomes Mtavruli unless [georgian] is
 * [KartuliUppercasing.PRESERVE]; Khutsuri keeps Unicode casing (Nuskhuri → Asomtavruli).
 * ტექსტი uppercase-ში. ლათინური ყოველთვის დიდდება; მხედრული ხდება მთავრული, თუ [georgian] არ არის
 * [KartuliUppercasing.PRESERVE]; ხუცური Unicode-ის რეგისტრს მისდევს (ნუსხური → ასომთავრული).
 *
 * ```kotlin
 * "Save შენახვა".kartuliUppercased() // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
 * "iPhone-ის ეკრანი".kartuliUppercased(georgian = KartuliUppercasing.PRESERVE) // "IPHONE-ის ეკრანი"
 * ```
 */
public fun CharSequence.kartuliUppercased(georgian: KartuliUppercasing = KartuliUppercasing.MTAVRULI): String {
    // Uppercase the runs that are not Georgian with the platform, so context-dependent mappings
    // (for example "ß" → "SS") still work inside each run.
    // არა-ქართულ მონაკვეთებს პლატფორმა ადიდებს, რომ კონტექსტური წესები (მაგალითად "ß" → "SS") იმუშაოს.
    val result = StringBuilder(length)
    val run = StringBuilder()
    fun flush() {
        result.append(run.toString().uppercase())
        run.setLength(0)
    }
    var i = 0
    while (i < length) {
        val codePoint = Character.codePointAt(this, i)
        i += Character.charCount(codePoint)
        val target = when (scriptOfCodePoint(codePoint)) {
            KartuliScript.MKHEDRULI ->
                if (georgian == KartuliUppercasing.MTAVRULI) convertCodePoint(codePoint, KartuliScript.MTAVRULI)
                else codePoint
            KartuliScript.NUSKHURI -> convertCodePoint(codePoint, KartuliScript.ASOMTAVRULI)
            KartuliScript.MTAVRULI, KartuliScript.ASOMTAVRULI -> codePoint
            else -> {
                run.appendCodePoint(codePoint)
                continue
            }
        }
        flush()
        result.appendCodePoint(target)
    }
    flush()
    return result.toString()
}

/**
 * Whether the text has a Mtavruli letter.
 * აქვს თუ არა ტექსტს მთავრული ასო.
 */
public val CharSequence.containsMtavruli: Boolean
    get() {
        var i = 0
        while (i < length) {
            val codePoint = Character.codePointAt(this, i)
            if (scriptOfCodePoint(codePoint) == KartuliScript.MTAVRULI) return true
            i += Character.charCount(codePoint)
        }
        return false
    }
