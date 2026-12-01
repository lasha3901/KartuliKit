// KartuliTranslit against the shared cases in rules/tests/translit.
// KartuliTranslit საერთო ტესტებით rules/tests/translit-იდან.

package com.lashasoft.kartulikit

import com.lashasoft.kartulikit.core.containsGeorgian
import com.lashasoft.kartulikit.translit.KartuliLayoutConversion
import com.lashasoft.kartulikit.translit.KartuliRomanization
import com.lashasoft.kartulikit.translit.kartuliKeyboardLayoutFixed
import com.lashasoft.kartulikit.translit.kartuliRomanized
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull

/** `"latinToGeorgian"` → `LATIN_TO_GEORGIAN` */
fun constantName(id: String): String = id.replace(Regex("([A-Z])"), "_$1").uppercase()

class TranslitTest {
    private val files = CaseFiles("translit")
    private val romanize = files.load("romanize", "romanize")
    private val layout = files.load("convert-keyboard-layout", "convertKeyboardLayout")

    @TestFactory
    fun kartuliRomanized() = romanize.tests { c ->
        val actual = when (val mark = c.optionString("ejectiveMark")) {
            null -> c.input.string.kartuliRomanized()
            else -> c.input.string.kartuliRomanized(
                KartuliRomanization(KartuliRomanization.EjectiveMark.valueOf(constantName(mark))),
            )
        }
        assertEquals(c.expected.string, actual)
    }

    @TestFactory
    fun kartuliKeyboardLayoutFixed() = layout.tests { c ->
        val conversion = KartuliLayoutConversion.valueOf(constantName(c.optionString("direction")!!))
        assertEquals(c.expected.string, c.input.string.kartuliKeyboardLayoutFixed(conversion))
    }

    @Test
    fun everyCaseFileIsUsed() = files.assertAllUsed()

    // Kotlin-only checks. / მხოლოდ Kotlin-ის შემოწმებები.

    @Test
    fun noGeorgianLetterRemainsInAnyScript() {
        val text = buildString {
            for (range in listOf(0x10A0..0x10FF, 0x1C90..0x1CBF, 0x2D00..0x2D2F)) for (c in range) appendCodePoint(c)
        }
        assertFalse(text.kartuliRomanized().containsGeorgian)
        assertFalse(text.kartuliRomanized(KartuliRomanization.NATIONAL_WITH_APOSTROPHES).containsGeorgian)
    }

    @Test
    fun latin() {
        assertEquals("gh", KartuliRomanization.NATIONAL.latin('ღ'))
        assertEquals("ts", KartuliRomanization.NATIONAL.latin('წ'))
        assertEquals("ts'", KartuliRomanization.NATIONAL_WITH_APOSTROPHES.latin('წ'))
        assertNull(KartuliRomanization.NATIONAL.latin('a'))
    }

    @Test
    fun defaultIsNational() = assertEquals(KartuliRomanization.NATIONAL, KartuliRomanization())
}
