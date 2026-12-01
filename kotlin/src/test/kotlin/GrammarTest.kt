// KartuliGrammar against the shared cases in rules/tests/grammar.
// KartuliGrammar საერთო ტესტებით rules/tests/grammar-იდან.

package com.lashasoft.kartulikit

import com.lashasoft.kartulikit.grammar.KartuliNoun
import com.lashasoft.kartulikit.grammar.KartuliNounForm
import com.lashasoft.kartulikit.grammar.kartuliAdjective
import com.lashasoft.kartulikit.grammar.kartuliAttached
import com.lashasoft.kartulikit.grammar.kartuliCounted
import com.lashasoft.kartulikit.grammar.kartuliNounStems
import com.lashasoft.kartulikit.numbers.KartuliNumberStyle
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class GrammarTest {
    private val files = CaseFiles("grammar")
    private val nounForm = files.load("noun-form", "nounForm")
    private val plural = files.load("plural", "plural")
    private val counted = files.load("counted", "counted")
    private val attached = files.load("attached", "attached")
    private val adjective = files.load("adjective", "adjective")
    private val stems = files.load("noun-stems", "nounStems")

    private fun noun(json: JsonElement): KartuliNoun {
        val input = json.jsonObject
        val value = KartuliNoun(
            input.getValue("word").string,
            syncopatedStem = input["syncopatedStem"]?.stringOrNull,
            adjectives = input["adjectives"]?.strings ?: emptyList(),
        )
        return if (input["plural"]?.bool == true) value.plural else value
    }

    private fun form(c: Case) = c.optionString("form")?.let { KartuliNounForm.valueOf(it.uppercase()) } ?: KartuliNounForm.NOMINATIVE

    @TestFactory
    fun nounForm() = nounForm.tests { c -> assertEquals(c.expected.string, noun(c.input).form(form(c))) }

    @TestFactory
    fun plural() = plural.tests { c -> assertEquals(c.expected.string, KartuliNoun(c.input.string).plural.word) }

    @TestFactory
    fun kartuliCounted() = counted.tests { c ->
        val input = c.input.jsonObject
        val numbers = c.optionString("numbers")?.let { KartuliNumberStyle.valueOf(it.uppercase()) } ?: KartuliNumberStyle.DIGITS
        assertEquals(c.expected.string, input.getValue("number").long.kartuliCounted(noun(input.getValue("noun")), form(c), numbers))
    }

    @TestFactory
    fun kartuliAttached() = attached.tests { c -> assertEquals(c.expected.string, c.input.string.kartuliAttached(form(c))) }

    @TestFactory
    fun kartuliAdjective() = adjective.tests { c -> assertEquals(c.expected.string, c.input.string.kartuliAdjective(form(c))) }

    @TestFactory
    fun kartuliNounStems() = stems.tests { c ->
        val actual = c.input.string.kartuliNounStems
        val expected = c.expected.jsonObject
        for (stem in expected["includes"]?.strings ?: emptyList()) assertTrue(stem in actual, "includes $stem: $actual")
        for (stem in expected["excludes"]?.strings ?: emptyList()) assertFalse(stem in actual, "excludes $stem")
        expected["isEmpty"]?.let { assertEquals(it.bool, actual.isEmpty()) }
    }

    @Test
    fun everyCaseFileIsUsed() = files.assertAllUsed()

    @Test
    fun kotlinOnly() {
        assertEquals("ხუთ ფაილში", 5.kartuliCounted(KartuliNoun("ფაილი"), KartuliNounForm.INSIDE, KartuliNumberStyle.WORDS))
        assertEquals("ნოემბრ", KartuliNoun("ნოემბერი").syncopatedStem)
        assertEquals(KartuliNoun("ფაილი"), KartuliNoun("ფაილი"))
    }
}
