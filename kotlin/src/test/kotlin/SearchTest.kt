// KartuliSearch against the shared cases in rules/tests/search.
// KartuliSearch საერთო ტესტებით rules/tests/search-იდან.

package com.lashasoft.kartulikit

import com.lashasoft.kartulikit.search.KartuliSearch
import com.lashasoft.kartulikit.search.kartuliMatches
import com.lashasoft.kartulikit.search.kartuliSearch
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import kotlin.math.abs
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class SearchTest {
    private val files = CaseFiles("search")
    private val key = files.load("key", "searchKey")
    private val matches = files.load("matches", "searchMatches")
    private val score = files.load("score", "searchScore")
    private val rank = files.load("rank", "searchRank")
    private val search = KartuliSearch()

    @TestFactory
    fun key() = key.tests { c -> assertEquals(c.expected.string, search.key(c.input.string)) }

    @TestFactory
    fun matches() = matches.tests { c ->
        val input = c.input.jsonObject
        val query = input.getValue("query").string
        val text = input.getValue("text").string
        val options = KartuliSearch.Options(
            matchesPrefix = c.optionBool("matchesPrefix") ?: true,
            typoTolerance = when (c.optionString("typoTolerance")) {
                null, "automatic" -> KartuliSearch.TypoTolerance.Automatic
                "none" -> KartuliSearch.TypoTolerance.None
                else -> error("unknown typoTolerance")
            },
            matchesWordForms = c.optionBool("matchesWordForms") ?: true,
        )
        assertEquals(c.expected.bool, KartuliSearch(options).matches(query, text))
        if (c.options == null) assertEquals(c.expected.bool, text.kartuliMatches(query))
    }

    @TestFactory
    fun score() = score.tests { c ->
        val input = c.input.jsonObject
        val actual = search.score(input.getValue("query").string, input.getValue("text").string)
        if (c.expected is JsonNull) {
            assertNull(actual)
        } else {
            val expected = c.expected.jsonPrimitive.content.toDouble()
            assertTrue(actual != null && abs(actual - expected) < 1e-9, "score $actual")
        }
    }

    @TestFactory
    fun kartuliSearch() = rank.tests { c ->
        val input = c.input.jsonObject
        assertEquals(c.expected.strings, input.getValue("items").strings.kartuliSearch(input.getValue("query").string))
    }

    @Test
    fun everyCaseFileIsUsed() = files.assertAllUsed()

    @Test
    fun withBy() {
        data class City(val name: String)
        val cities = listOf(City("ბათუმი"), City("თბილისი"))
        assertEquals(listOf(City("თბილისი")), cities.kartuliSearch("tbilisi") { it.name })
        assertEquals(true, KartuliSearch(KartuliSearch.Options(typoTolerance = KartuliSearch.TypoTolerance.Maximum(1))).matches("tbilisu", "თბილისი"))
    }
}
