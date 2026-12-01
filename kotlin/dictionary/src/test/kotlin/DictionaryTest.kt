// kartulikit-dictionary against the shared cases in rules/tests/dictionary.
// kartulikit-dictionary საერთო ტესტებით rules/tests/dictionary-იდან.

package com.lashasoft.kartulikit.dictionary

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import java.io.File
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

private val rules = File(System.getProperty("kartulikit.rules") ?: "../../rules")

private fun cases(file: String, function: String): List<JsonObject> {
    val json = Json.parseToJsonElement(rules.resolve("tests/dictionary/$file.json").readText()).jsonObject
    assertEquals(function, json.getValue("function").jsonPrimitive.content)
    return json.getValue("cases").jsonArray.map { it.jsonObject }
}

class DictionaryTest {
    @TestFactory
    fun fromInformalLatin(): List<DynamicTest> = cases("from-informal-latin", "fromInformalLatin").map { c ->
        val input = c.getValue("input").jsonPrimitive.content
        val expected = c.getValue("expected").jsonPrimitive.content
        DynamicTest.dynamicTest("$input → $expected") { assertEquals(expected, input.kartuliFromInformalLatin()) }
    }

    @TestFactory
    fun informalCandidates(): List<DynamicTest> = cases("informal-candidates", "informalCandidates").map { c ->
        val input = c.getValue("input").jsonPrimitive.content
        val expected = c.getValue("expected").jsonArray.map { it.jsonPrimitive.content }
        val limit = c["options"]?.jsonObject?.get("limit")?.jsonPrimitive?.int ?: 5
        DynamicTest.dynamicTest("$input → $expected") { assertEquals(expected, input.kartuliInformalCandidates(limit)) }
    }

    @Test
    fun everyCaseFileIsUsed() {
        assertEquals(
            listOf("from-informal-latin.json", "informal-candidates.json"),
            rules.resolve("tests/dictionary").list()!!.sorted(),
        )
    }

    @Test
    fun bundledList() {
        val list = KartuliWordList.shared
        assertTrue(list.count > 200_000)
        assertTrue(list.contains("თბილისში"))
        assertFalse(list.contains("ქუდიქუდი"))
        assertEquals(4561, list.frequency("ქუდი"))
        assertEquals(2173, list.frequency("კუდი"))
        assertNull(list.frequency("ქუდიი"))
    }

    @Test
    fun customList() {
        val small = KartuliWordList("კუდი\t9\nქუდი\t1\n")
        assertEquals(2, small.count)
        assertEquals(listOf("კუდი", "ქუდი"), "kudi".kartuliInformalCandidates(wordList = small))
        assertEquals("კუდი", "kudi".kartuliFromInformalLatin(small))
        assertEquals("ჩითი", "chiti".kartuliFromInformalLatin(small))
    }
}
