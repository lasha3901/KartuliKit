// KartuliCasing against the shared cases in rules/tests/casing.
// KartuliCasing საერთო ტესტებით rules/tests/casing-იდან.

package com.lashasoft.kartulikit

import com.lashasoft.kartulikit.casing.KartuliUppercasing
import com.lashasoft.kartulikit.casing.containsMtavruli
import com.lashasoft.kartulikit.casing.kartuliUppercased
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import kotlin.test.assertEquals

class CasingTest {
    private val files = CaseFiles("casing")
    private val uppercase = files.load("uppercase", "uppercase")
    private val lowercase = files.load("lowercase", "lowercase")
    private val containsMtavruli = files.load("contains-mtavruli", "containsMtavruli")

    @TestFactory
    fun kartuliUppercased() = uppercase.tests { c ->
        val actual = when (val georgian = c.optionString("georgian")) {
            null -> c.input.string.kartuliUppercased()
            else -> c.input.string.kartuliUppercased(georgian = KartuliUppercasing.valueOf(georgian.uppercase()))
        }
        assertEquals(c.expected.string, actual)
    }

    // Kotlin has no lowercase helper: the built-in lowercase() already does it (Android 9+ for Mtavruli).
    // Kotlin-ში lowercase დამხმარე არ არის: ჩაშენებული lowercase() უკვე ასე აკეთებს (მთავრულზე Android 9+).
    @TestFactory
    fun lowercase() = lowercase.tests { c -> assertEquals(c.expected.string, c.input.string.lowercase()) }

    @TestFactory
    fun containsMtavruli() = containsMtavruli.tests { c ->
        assertEquals(c.expected.bool, c.input.string.containsMtavruli)
    }

    @Test
    fun everyCaseFileIsUsed() = files.assertAllUsed()
}
