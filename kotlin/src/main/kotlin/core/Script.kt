// KartuliCore: scripts, mixed-script words, script conversion.
// KartuliCore: დამწერლობები, შერეული სიტყვები, დამწერლობის გადაყვანა.

package com.lashasoft.kartulikit.core

/**
 * A script KartuliKit tells apart: the four Georgian scripts, Latin and Cyrillic.
 * The order of the entries breaks ties in [dominantKartuliScript].
 * დამწერლობა, რომელსაც KartuliKit არჩევს: ოთხი ქართული, ლათინური და კირილიცა.
 * ჩანაწერების რიგით წყდება თანაბრობა [dominantKartuliScript]-ში.
 *
 * @property id The name used in Swift, TypeScript and the shared rules (`"mkhedruli"`).
 *   სახელი Swift-ში, TypeScript-სა და საერთო წესებში (`"mkhedruli"`).
 */
public enum class KartuliScript(public val id: String) {
    /** მხედრული: ქართული */
    MKHEDRULI("mkhedruli"),

    /** მთავრული: ᲥᲐᲠᲗᲣᲚᲘ */
    MTAVRULI("mtavruli"),

    /** ასომთავრული (ხუცური, uppercase): ႵႠႰႧႳႪႨ */
    ASOMTAVRULI("asomtavruli"),

    /** ნუსხური (ხუცური, lowercase): ⴕⴀⴐⴇⴓⴊⴈ */
    NUSKHURI("nuskhuri"),

    /** Latin / ლათინური */
    LATIN("latin"),

    /** Cyrillic / კირილიცა */
    CYRILLIC("cyrillic");

    /**
     * Whether the script is one of the Georgian scripts.
     * არის თუ არა დამწერლობა ქართული.
     */
    public val isGeorgian: Boolean get() = this != LATIN && this != CYRILLIC

    public companion object {
        /**
         * The script with this [id], or `null`.
         * დამწერლობა ამ [id]-ით, ან `null`.
         */
        public fun fromId(id: String): KartuliScript? = entries.firstOrNull { it.id == id }
    }
}

/**
 * The script of the character, or `null` for digits, punctuation, spaces and other scripts.
 * სიმბოლოს დამწერლობა, ან `null` ციფრებისთვის, პუნქტუაციისთვის, ჰარისა და სხვა დამწერლობებისთვის.
 *
 * ```kotlin
 * 'ქ'.kartuliScript // KartuliScript.MKHEDRULI
 * 'Ქ'.kartuliScript // KartuliScript.MTAVRULI
 * '5'.kartuliScript // null
 * ```
 */
public val Char.kartuliScript: KartuliScript? get() = scriptOfCodePoint(code)

/**
 * Whether the character is a letter of a Georgian script.
 * არის თუ არა სიმბოლო ქართული დამწერლობის ასო.
 */
public val Char.isGeorgianLetter: Boolean get() = kartuliScript?.isGeorgian == true

/**
 * The scripts of the letters in the text.
 * ტექსტის ასოების დამწერლობები.
 *
 * ```kotlin
 * "Hello გამარჯობა".kartuliScripts // [LATIN, MKHEDRULI]
 * ```
 */
public val CharSequence.kartuliScripts: Set<KartuliScript>
    get() = codePointList().mapNotNullTo(LinkedHashSet()) { scriptOfCodePoint(it) }

/**
 * The script with the most letters in the text; a tie goes to the earlier entry of [KartuliScript].
 * დამწერლობა, რომელსაც ტექსტში ყველაზე მეტი ასო აქვს; თანაბრობისას - [KartuliScript]-ში უფრო ადრე მყოფი.
 *
 * ```kotlin
 * "Right of Way - საგზაო წესები".dominantKartuliScript // KartuliScript.MKHEDRULI
 * ```
 */
public val CharSequence.dominantKartuliScript: KartuliScript?
    get() {
        val counts = codePointList().mapNotNull { scriptOfCodePoint(it) }.groupingBy { it }.eachCount()
        var best: KartuliScript? = null
        for (script in KartuliScript.entries) {
            val count = counts[script] ?: continue
            if (best == null || count > counts.getValue(best)) best = script
        }
        return best
    }

/**
 * Whether the text has a letter of any Georgian script.
 * აქვს თუ არა ტექსტს რომელიმე ქართული დამწერლობის ასო.
 */
public val CharSequence.containsGeorgian: Boolean
    get() = codePointList().any { scriptOfCodePoint(it)?.isGeorgian == true }

private fun isWordCodePoint(codePoint: Int): Boolean {
    if (codePoint == '-'.code || codePoint == '\''.code || Character.isAlphabetic(codePoint)) return true
    return when (Character.getType(codePoint).toByte()) {
        Character.DECIMAL_DIGIT_NUMBER, Character.LETTER_NUMBER, Character.OTHER_NUMBER -> true
        else -> false
    }
}

/**
 * The words of the text that mix Georgian with another script, for example a Latin look-alike letter.
 * A brand with a Georgian ending (`iPhone-ის`) is reported too: the caller decides.
 * ტექსტის სიტყვები, რომლებშიც ქართული სხვა დამწერლობასთანაა შერეული (მაგ. ლათინური მსგავსი ასო).
 * ბრენდი ქართული დაბოლოებით (`iPhone-ის`) ასევე ჩანს: გადაწყვეტს გამომძახებელი.
 *
 * ```kotlin
 * "თბილისი და ქუთaისი".kartuliMixedScriptWords // ["ქუთaისი"]
 * ```
 */
public val CharSequence.kartuliMixedScriptWords: List<String>
    get() {
        val words = ArrayList<String>()
        val word = StringBuilder()
        fun flush() {
            if (word.isEmpty()) return
            val scripts = word.kartuliScripts
            if (scripts.any { it.isGeorgian } && scripts.any { !it.isGeorgian }) words.add(word.toString())
            word.setLength(0)
        }
        for (codePoint in codePointList()) {
            if (isWordCodePoint(codePoint)) word.appendCodePoint(codePoint) else flush()
        }
        flush()
        return words
    }

/**
 * The text with the letters of every Georgian script converted to [script]. Other characters stay.
 * ტექსტი, რომლის ყველა ქართული დამწერლობის ასო [script]-შია გადაყვანილი. სხვა სიმბოლოები რჩება.
 *
 * ```kotlin
 * "ᲗᲑᲘᲚᲘᲡᲘ".kartuliConverted(to = KartuliScript.MKHEDRULI) // "თბილისი"
 * "ქართველი".kartuliConverted(to = KartuliScript.ASOMTAVRULI) // "ႵႠႰႧႥႤႪႨ"
 * ```
 */
public fun CharSequence.kartuliConverted(to: KartuliScript): String {
    val result = StringBuilder(length)
    for (codePoint in codePointList()) result.appendCodePoint(convertCodePoint(codePoint, to))
    return result.toString()
}
