// kartulikit-dictionary: Latin → Georgian with a word list (Swift: KartuliDictionary).
// kartulikit-dictionary: ლათინურიდან ქართულად სიტყვების სიით (Swift: KartuliDictionary).
//
// Rules D1-D5 (Lasha, 2026-12-01), see docs/API-v1.1-Dictionary.md. Data credits: META-INF/NOTICE.
// წესები D1-D5 (ლაშა, 2026-12-01), იხ. docs/API-v1.1-Dictionary.md. მონაცემების ავტორები: META-INF/NOTICE.

package com.lashasoft.kartulikit.dictionary

/**
 * About 200 000 Georgian word forms with how often each one is used.
 * დაახლოებით 200 000 ქართული სიტყვის ფორმა, თითოეულის სიხშირით.
 *
 * ```kotlin
 * KartuliWordList.shared.contains("ქუდი")    // true
 * KartuliWordList.shared.frequency("ქუდი")   // 4561
 * ```
 *
 * @param tsv `form<TAB>count` lines sorted by code points. / `ფორმა<TAB>რაოდენობა` ხაზები, კოდური წერტილებით დალაგებული.
 */
public class KartuliWordList(tsv: String) {
    private val forms: Array<String>
    private val counts: IntArray

    init {
        val formList = ArrayList<String>(210_000)
        val countList = ArrayList<Int>(210_000)
        for (line in tsv.split('\n')) {
            if (line.isEmpty()) continue
            val tab = line.indexOf('\t')
            formList.add(if (tab < 0) line else line.substring(0, tab))
            countList.add(if (tab < 0) 0 else line.substring(tab + 1).toIntOrNull() ?: 0)
        }
        forms = formList.toTypedArray()
        counts = countList.toIntArray()
    }

    /** The number of word forms. / სიტყვის ფორმების რაოდენობა. */
    public val count: Int get() = forms.size

    /** `true` if the list has this exact form. / `true`, თუ სიაში ზუსტად ეს ფორმაა. */
    public fun contains(form: String): Boolean = indexOf(form) != null

    /**
     * How many times the form was seen in the frequency list; `0` for a Hunspell-only form, `null` if it is not in the list.
     * რამდენჯერ შეგვხვდა ფორმა სიხშირის სიაში; `0` - მხოლოდ Hunspell-შია, `null` - სიაში არ არის.
     */
    public fun frequency(form: String): Int? = indexOf(form)?.let { counts[it] }

    internal fun indexOf(form: String): Int? {
        val index = lowerBound(form)
        return if (index < forms.size && forms[index] == form) index else null
    }

    internal fun hasPrefix(prefix: String): Boolean {
        val index = lowerBound(prefix)
        return index < forms.size && forms[index].startsWith(prefix)
    }

    internal fun formAt(index: Int): String = forms[index]
    internal fun countAt(index: Int): Int = counts[index]

    // UTF-16 order = code point order for Georgian (all in the BMP). / ქართულისთვის UTF-16-ის რიგი = კოდური წერტილების რიგი.
    private fun lowerBound(key: String): Int {
        var low = 0
        var high = forms.size
        while (low < high) {
            val middle = (low + high) ushr 1
            if (forms[middle] < key) low = middle + 1 else high = middle
        }
        return low
    }

    public companion object {
        /** The bundled word list, read on first use. / ჩაშენებული სია, იკითხება პირველ გამოყენებაზე. */
        public val shared: KartuliWordList by lazy {
            val stream = KartuliWordList::class.java.getResourceAsStream("/com/lashasoft/kartulikit/dictionary/words.tsv")
                ?: error("words.tsv is missing from the kartulikit-dictionary jar")
            KartuliWordList(stream.use { String(it.readBytes(), Charsets.UTF_8) })
        }
    }
}

/**
 * Turns Georgian typed in Latin letters into Georgian script: each Latin word becomes the most frequent Georgian word whose letters fit;
 * a word not in the list is converted letter by letter (t→თ, k→ქ, p→პ, ch→ჩ, ts→ც, tch→ჭ, f→ფ). A Latin word with a
 * digit or a capital letter after the first one (`iPhone`, `MP3`, `OK`) stays Latin; Shift letters C J R S T W Z inside a word
 * are read as on the Georgian keyboard when the word is in the list (`mSvenieri` → მშვენიერი).
 *
 * ლათინური ასოებით აკრეფილ ქართულს გადაიყვანს ქართულ ასოებზე: თითოეული სიტყვა ხდება ყველაზე ხშირი შესაფერისი ქართული სიტყვა; სიაში არმყოფი
 * ასო-ასო გადადის. სიტყვა ციფრით ან დიდი ასოთი პირველის შემდეგ ლათინურად რჩება.
 *
 * ```kotlin
 * "gamarjoba, rogor xar?".kartuliFromInformalLatin()  // "გამარჯობა, როგორ ხარ?"
 * "axali iPhone".kartuliFromInformalLatin()           // "ახალი iPhone"
 * ```
 */
public fun String.kartuliFromInformalLatin(wordList: KartuliWordList = KartuliWordList.shared): String =
    WORD.replace(this) { InformalLatin.convert(it.value, wordList) }

/**
 * Georgian words from the list that this one Latin word can be, most frequent first; empty when nothing fits.
 * სიის ქართული სიტყვები, რომლებიც ეს ერთი ლათინური სიტყვა შეიძლება იყოს, ხშირი პირველი; ცარიელი, თუ არაფერი ერგება.
 *
 * ```kotlin
 * "kudi".kartuliInformalCandidates()  // ["ქუდი", "კუდი"]
 * ```
 */
public fun String.kartuliInformalCandidates(limit: Int = 5, wordList: KartuliWordList = KartuliWordList.shared): List<String> {
    if (limit <= 0 || !WORD.matches(this)) return emptyList()
    return InformalLatin.candidates(this, wordList).take(limit).map(wordList::formAt)
}

private val WORD = Regex("[A-Za-z0-9]+")

internal object InformalLatin {
    @Suppress("UNCHECKED_CAST")
    private val units = SharedRules.informalLetters["units"] as Map<String, List<String>>

    @Suppress("UNCHECKED_CAST")
    private val singles = SharedRules.informalLetters["singles"] as Map<String, List<String>>

    /** Georgian letters for the units starting at `index`, longest first. / ქართული ასოები `index`-ზე, გრძელი პირველი. */
    fun options(word: String, index: Int): List<Pair<Int, List<String>>> {
        val result = ArrayList<Pair<Int, List<String>>>(3)
        for (length in intArrayOf(3, 2)) {
            if (index + length > word.length) continue
            units[word.substring(index, index + length).lowercase()]?.let { result.add(length to it) }
        }
        val char = word[index].toString()
        (singles[char] ?: singles[char.lowercase()])?.let { result.add(1 to it) }
        return result
    }

    /** Indexes of all fitting forms, most frequent first (ties: code point order). / შესაფერისი ფორმების ინდექსები. */
    fun candidates(word: String, wordList: KartuliWordList): List<Int> {
        val found = HashSet<Int>()
        fun walk(index: Int, prefix: String) {
            if (index == word.length) {
                wordList.indexOf(prefix)?.let(found::add)
                return
            }
            for ((length, letters) in options(word, index)) {
                for (letter in letters) {
                    val next = prefix + letter
                    if (wordList.hasPrefix(next)) walk(index + length, next)
                }
            }
        }
        walk(0, "")
        return found.sortedWith(compareByDescending<Int> { wordList.countAt(it) }.thenBy { it })
    }

    /** Capitals that are Shift letters on the Georgian keyboard (S = შ). / დიდი ასოები, რომლებიც ქართულ განლაგებაზე Shift-ის ასოებია. */
    private const val SHIFT_LETTERS = "CJRSTWZ"

    /** One Latin word → Georgian (D2, D3). / ერთი ლათინური სიტყვა → ქართული. */
    fun convert(word: String, wordList: KartuliWordList): String {
        val inner = word.drop(1)
        if (word.any { it in '0'..'9' } || inner.any { it in 'A'..'Z' && it !in SHIFT_LETTERS }) return word
        candidates(word, wordList).firstOrNull()?.let { return wordList.formAt(it) }
        // Only Shift letters inside (mSvenieri) but no list word: stays Latin (iTunes).
        // შიგნით მხოლოდ Shift-ის ასოები (mSvenieri), მაგრამ სიაში არ არის: ლათინურად რჩება (iTunes).
        if (inner.any { it in 'A'..'Z' }) return word
        // Not in the list: letter by letter, longest unit first, first letter of each (D2).
        // სიაში არ არის: ასო-ასო, ჯერ გრძელი ერთეული, თითოეულის პირველი ასო (D2).
        val result = StringBuilder()
        var index = 0
        while (index < word.length) {
            val option = options(word, index).firstOrNull()
            if (option != null) {
                result.append(option.second[0])
                index += option.first
            } else {
                result.append(word[index])
                index += 1
            }
        }
        return result.toString()
    }
}
