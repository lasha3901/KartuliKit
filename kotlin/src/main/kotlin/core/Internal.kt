// Helpers shared by the KartuliKit modules; `internal`, so not part of the public API.
// KartuliKit-ის მოდულების საერთო დამხმარეები; `internal`-ია, საჯარო API-ში არ შედის.

package com.lashasoft.kartulikit.core

// Reading the generated tables (plain maps and lists). / გენერირებული ცხრილების კითხვა (map-ები და list-ები).

@Suppress("UNCHECKED_CAST")
internal fun Map<String, Any?>.map(key: String): Map<String, Any?> = this[key] as Map<String, Any?>

@Suppress("UNCHECKED_CAST")
internal fun <T> Map<String, Any?>.list(key: String): List<T> = this[key] as List<T>

internal fun Map<String, Any?>.string(key: String): String = this[key] as String

internal fun Map<String, Any?>.int(key: String): Int = (this[key] as Number).toInt()

internal fun Map<String, Any?>.double(key: String): Double = (this[key] as Number).toDouble()

// Scripts / დამწერლობები

private val ranges: List<Triple<KartuliScript, Int, Int>> = KartuliScript.entries.flatMap { script ->
    SharedRules.scripts.map("scripts").list<List<String>>(script.id).map { (low, high) ->
        Triple(script, low.toInt(16), high.toInt(16))
    }
}

internal val invisibles: Set<Int> = SharedRules.scripts.list<String>("invisibles").map { it.toInt(16) }.toSet()

/**
 * The script of one code point, or `null` for digits, punctuation, spaces and other scripts.
 * ერთი სიმბოლოს დამწერლობა, ან `null` ციფრებისთვის, პუნქტუაციისთვის, ჰარისა და სხვა დამწერლობებისთვის.
 */
internal fun scriptOfCodePoint(codePoint: Int): KartuliScript? {
    for ((script, low, high) in ranges) {
        if (codePoint < low || codePoint > high) continue
        // Latin and Cyrillic count only letters. / ლათინური და კირილიცა მხოლოდ ასოებს ითვლის.
        if (script == KartuliScript.LATIN || script == KartuliScript.CYRILLIC) {
            return if (Character.isAlphabetic(codePoint)) script else null
        }
        return script
    }
    return null
}

// Unicode orders all four Georgian scripts the same way, so each letter maps by its offset.
// Unicode-ში ოთხივე ქართული დამწერლობა ერთი რიგითაა, ამიტომ ასოები ოფსეტით ემთხვევა.
private fun scriptStart(script: KartuliScript?): Int? = when (script) {
    KartuliScript.MKHEDRULI -> 0x10D0
    KartuliScript.MTAVRULI -> 0x1C90
    KartuliScript.ASOMTAVRULI -> 0x10A0
    KartuliScript.NUSKHURI -> 0x2D00
    else -> null
}

internal fun convertCodePoint(codePoint: Int, to: KartuliScript): Int {
    val fromStart = scriptStart(scriptOfCodePoint(codePoint)) ?: return codePoint
    val toStart = scriptStart(to) ?: return codePoint
    val result = codePoint - fromStart + toStart
    // Letters without a form in the target script stay. / ასო, რომელსაც სამიზნე დამწერლობაში ფორმა არ აქვს, რჩება.
    return if (scriptOfCodePoint(result) == to) result else codePoint
}

/** The code points of the text. / ტექსტის code point-ები. */
internal fun CharSequence.codePointList(): List<Int> {
    val result = ArrayList<Int>(length)
    var i = 0
    while (i < length) {
        val codePoint = Character.codePointAt(this, i)
        result.add(codePoint)
        i += Character.charCount(codePoint)
    }
    return result
}

/** Unicode `White_Space` (Java's `isWhitespace` leaves out no-break spaces). / Unicode `White_Space`. */
internal fun isUnicodeWhitespace(codePoint: Int): Boolean = when (codePoint) {
    in 0x09..0x0D, 0x20, 0x85, 0xA0, 0x1680, in 0x2000..0x200A, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000 -> true
    else -> false
}

// `\X` (Java 9+, and ICU on Android) knows emoji sequences; Java 8 falls back to BreakIterator.
// `\X` (Java 9+, და Android-ის ICU) emoji-ს თანმიმდევრობებს ცნობს; Java 8-ზე BreakIterator გამოიყენება.
private val graphemePattern: java.util.regex.Pattern? =
    try { java.util.regex.Pattern.compile("\\X") } catch (_: IllegalArgumentException) { null }

/**
 * The user-perceived characters (grapheme clusters) of the text, like Swift's `Character`s.
 * ტექსტის ხილული სიმბოლოები (grapheme cluster), როგორც Swift-ის `Character`.
 */
internal fun CharSequence.graphemes(): List<String> {
    val text = toString()
    val result = ArrayList<String>(text.length)
    if (graphemePattern != null) {
        val matcher = graphemePattern.matcher(text)
        while (matcher.find()) result.add(matcher.group())
        return result
    }
    val iterator = java.text.BreakIterator.getCharacterInstance(java.util.Locale.ROOT)
    iterator.setText(text)
    var start = iterator.first()
    var end = iterator.next()
    while (end != java.text.BreakIterator.DONE) {
        result.add(text.substring(start, end))
        start = end
        end = iterator.next()
    }
    return result
}
