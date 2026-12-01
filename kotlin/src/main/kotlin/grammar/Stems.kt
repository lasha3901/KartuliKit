// Noun stems for search; shared with KartuliSearch, not part of the public API.
// სახელის ფუძეები ძებნისთვის; KartuliSearch-თანაა საერთო, საჯარო API-ში არ შედის.

package com.lashasoft.kartulikit.grammar

import com.lashasoft.kartulikit.core.int
import com.lashasoft.kartulikit.core.list
import com.lashasoft.kartulikit.core.map
import com.lashasoft.kartulikit.core.string

private val stemRules = SharedRules.nounStems

/** Full stems of the syncopated ones: იანვრ → იანვარ. / შეკვეცილი ფუძის სრული ფუძე. */
internal val unsyncopatedStems: Map<String, String> =
    SharedRules.nouns.map("knownStems").entries.associate { (word, stem) -> (stem as String) to word.dropLast(1) }

/** The tables of [nounStems]. / [nounStems]-ის ცხრილები. */
internal class StemTables(
    val endings: List<String>,
    val pluralMarker: String,
    val finalVowels: List<String>,
    val unsyncopated: Map<String, String>,
    val length: (String) -> Int,
)

/** The Georgian tables. / ქართული ცხრილები. */
internal val georgianStemTables = StemTables(
    endings = stemRules.list("formEndings"),
    pluralMarker = stemRules.string("pluralMarker"),
    finalVowels = stemRules.list("droppedFinalVowels"),
    unsyncopated = unsyncopatedStems,
    length = { stem -> stem.codePointCount(0, stem.length) },
)

private val minimumStemLength = stemRules.int("minimumStemLength")

/**
 * Possible noun stems of [word]: remove one ending, then the plural marker, then optionally one final vowel;
 * map a syncopated stem back; keep stems of at least `minimumStemLength` letters.
 * [word]-ის შესაძლო ფუძეები: ერთი დაბოლოება, მერე მრავლობითის ნიშანი, მერე, სურვილისამებრ, ბოლო ხმოვანი.
 */
internal fun nounStems(word: String, tables: StemTables): Set<String> {
    val bases = arrayListOf(word)
    for (ending in tables.endings) if (word.endsWith(ending)) bases.add(word.dropLast(ending.length))
    // The plural: ფაილებ(ში) → ფაილ. / მრავლობითი.
    for (base in bases.toList()) {
        if (base.endsWith(tables.pluralMarker)) bases.add(base.dropLast(tables.pluralMarker.length))
    }
    val result = LinkedHashSet<String>()
    for (base in bases) {
        val candidates = arrayListOf(base)
        // The final vowel: მანქანა → მანქან. / ბოლო ხმოვანი.
        for (vowel in tables.finalVowels) if (base.endsWith(vowel)) candidates.add(base.dropLast(vowel.length))
        for (candidate in candidates) result.add(tables.unsyncopated[candidate] ?: candidate)
    }
    return result.filterTo(LinkedHashSet()) { tables.length(it) >= minimumStemLength }
}
