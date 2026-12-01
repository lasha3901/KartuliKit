// KartuliCore against the shared cases in rules/tests/core.
// KartuliCore საერთო ტესტებით rules/tests/core-იდან.

package com.lashasoft.kartulikit

import com.lashasoft.kartulikit.core.KartuliNormalizationOption
import com.lashasoft.kartulikit.core.KartuliScript
import com.lashasoft.kartulikit.core.containsGeorgian
import com.lashasoft.kartulikit.core.dominantKartuliScript
import com.lashasoft.kartulikit.core.isGeorgianLetter
import com.lashasoft.kartulikit.core.kartuliConverted
import com.lashasoft.kartulikit.core.kartuliMixedScriptWords
import com.lashasoft.kartulikit.core.kartuliNormalized
import com.lashasoft.kartulikit.core.kartuliScript
import com.lashasoft.kartulikit.core.kartuliScripts
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class CoreTest {
    private val files = CaseFiles("core")
    private val scripts = files.load("scripts", "scripts")
    private val containsGeorgian = files.load("contains-georgian", "containsGeorgian")
    private val mixed = files.load("mixed-script-words", "kartuliMixedScriptWords")
    private val convert = files.load("convert-script", "kartuliConverted")
    private val normalize = files.load("normalize", "normalize")

    private fun script(id: String?) = id?.let { KartuliScript.fromId(it)!! }

    @TestFactory
    fun kartuliScripts() = scripts.tests { c ->
        val expected = c.expected.jsonObject
        assertEquals(script(expected.getValue("dominant").stringOrNull), c.input.string.dominantKartuliScript)
        expected["scripts"]?.let { list ->
            assertEquals(list.strings.map { script(it) }.toSet(), c.input.string.kartuliScripts)
        }
    }

    @TestFactory
    fun containsGeorgian() = containsGeorgian.tests { c ->
        assertEquals(c.expected.bool, c.input.string.containsGeorgian)
    }

    @TestFactory
    fun kartuliMixedScriptWords() = mixed.tests { c ->
        assertEquals(c.expected.strings, c.input.string.kartuliMixedScriptWords)
    }

    @TestFactory
    fun kartuliConverted() = convert.tests { c ->
        assertEquals(c.expected.string, c.input.string.kartuliConverted(to = script(c.optionString("to"))!!))
    }

    @TestFactory
    fun kartuliNormalized() = normalize.tests { c ->
        val names = c.option("options")?.strings
        val actual = if (names == null) {
            c.input.string.kartuliNormalized()
        } else {
            c.input.string.kartuliNormalized(names.map { normalizationOption(it) }.toSet())
        }
        assertEquals(c.expected.string, actual)
    }

    @Test
    fun everyCaseFileIsUsed() = files.assertAllUsed()

    // Kotlin-only checks: single characters. / მხოლოდ Kotlin-ის შემოწმებები: ცალკეული სიმბოლოები.

    @Test
    fun lettersOfEveryScript() {
        assertEquals(KartuliScript.MKHEDRULI, 'ქ'.kartuliScript)
        assertEquals(KartuliScript.MTAVRULI, 'Ქ'.kartuliScript)
        assertEquals(KartuliScript.ASOMTAVRULI, 'Ⴕ'.kartuliScript)
        assertEquals(KartuliScript.NUSKHURI, 'ⴕ'.kartuliScript)
        assertEquals(KartuliScript.LATIN, 'k'.kartuliScript)
        assertEquals(KartuliScript.CYRILLIC, 'к'.kartuliScript)
    }

    @Test
    fun noScript() {
        for (character in listOf('5', ' ', '„', '჻', 'ჼ', '×')) assertNull(character.kartuliScript, "$character")
    }

    @Test
    fun isGeorgianLetter() {
        assertTrue('ა'.isGeorgianLetter)
        assertTrue('Ა'.isGeorgianLetter)
        assertFalse('a'.isGeorgianLetter)
        assertFalse('1'.isGeorgianLetter)
    }

    @Test
    fun scriptIds() {
        assertEquals(
            listOf("mkhedruli", "mtavruli", "asomtavruli", "nuskhuri", "latin", "cyrillic"),
            KartuliScript.entries.map { it.id },
        )
    }
}

/** `"collapseWhitespace"` → `COLLAPSE_WHITESPACE` */
fun normalizationOption(name: String): KartuliNormalizationOption =
    KartuliNormalizationOption.valueOf(name.replace(Regex("([A-Z])"), "_$1").uppercase())
