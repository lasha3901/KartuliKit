// KartuliNumbers against the shared cases in rules/tests/numbers.
// KartuliNumbers საერთო ტესტებით rules/tests/numbers-იდან.

package com.lashasoft.kartulikit

import com.lashasoft.kartulikit.numbers.KartuliAlphabeticNumeralScript
import com.lashasoft.kartulikit.numbers.KartuliMoney
import com.lashasoft.kartulikit.numbers.kartuliAlphabeticNumeral
import com.lashasoft.kartulikit.numbers.kartuliOrdinalShort
import com.lashasoft.kartulikit.numbers.kartuliOrdinalWords
import com.lashasoft.kartulikit.numbers.kartuliWords
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import org.junit.jupiter.api.assertThrows
import kotlin.test.assertEquals

class NumbersTest {
    private val files = CaseFiles("numbers")
    private val cardinal = files.load("cardinal-words", "cardinalWords")
    private val ordinal = files.load("ordinal-words", "ordinalWords")
    private val short = files.load("ordinal-short", "ordinalShort")
    private val money = files.load("money-words", "moneyWords")
    private val alphabetic = files.load("alphabetic-numeral", "alphabeticNumeral")

    @TestFactory
    fun kartuliWords() = cardinal.tests { c ->
        assertEquals(c.expected.stringOrNull, c.input.long.kartuliWords)
        if (c.input.long in Int.MIN_VALUE..Int.MAX_VALUE && c.expected.stringOrNull != null) {
            assertEquals(c.expected.string, c.input.long.toInt().kartuliWords, "Int")
        }
    }

    @TestFactory
    fun kartuliOrdinalWords() = ordinal.tests { c -> assertEquals(c.expected.stringOrNull, c.input.long.kartuliOrdinalWords) }

    @TestFactory
    fun kartuliOrdinalShort() = short.tests { c -> assertEquals(c.expected.stringOrNull, c.input.long.kartuliOrdinalShort) }

    @TestFactory
    fun moneyWords() = money.tests { c ->
        val input = c.input.jsonObject
        val value = KartuliMoney.fromMinorUnits(
            input.getValue("minorUnits").long,
            KartuliMoney.Currency.valueOf(input.getValue("currency").string.uppercase()),
        )
        val actual = value.words(
            includeZeroMajor = c.optionBool("includeZeroMajor") ?: false,
            includeZeroMinor = c.optionBool("includeZeroMinor") ?: false,
        )
        assertEquals(c.expected.stringOrNull, actual)
    }

    @TestFactory
    fun kartuliAlphabeticNumeral() = alphabetic.tests { c ->
        val actual = when (val script = c.optionString("script")) {
            null -> c.input.long.kartuliAlphabeticNumeral()
            else -> c.input.long.kartuliAlphabeticNumeral(KartuliAlphabeticNumeralScript.valueOf(script.uppercase()))
        }
        assertEquals(c.expected.stringOrNull, actual)
    }

    @Test
    fun everyCaseFileIsUsed() = files.assertAllUsed()

    // Kotlin-only checks. / მხოლოდ Kotlin-ის შემოწმებები.

    @Test
    fun moneyFromMajorAndMinor() {
        val value = KartuliMoney(-5, 30, KartuliMoney.Currency.LARI)
        assertEquals(-530, value.minorUnits)
        assertEquals(5, value.major)
        assertEquals(30, value.minor)
        assertEquals("მინუს ხუთი ლარი და ოცდაათი თეთრი", value.words())
        assertEquals("ხუთი ევრო", KartuliMoney(5, currency = KartuliMoney.Currency.EURO).words())
        assertEquals(KartuliMoney.fromMinorUnits(500, KartuliMoney.Currency.EURO), KartuliMoney(5, 0, KartuliMoney.Currency.EURO))
        assertEquals("ლარი", KartuliMoney.Currency.LARI.majorUnitName)
        assertEquals("ცენტი", KartuliMoney.Currency.DOLLAR.minorUnitName)
    }

    @Test
    fun minorOutsideRangeThrows() {
        assertThrows<IllegalArgumentException> { KartuliMoney(5, 100, KartuliMoney.Currency.LARI) }
        assertThrows<IllegalArgumentException> { KartuliMoney(5, -1, KartuliMoney.Currency.LARI) }
    }

    @Test
    fun intOverloads() {
        assertEquals("ოცდაერთი", 21.kartuliWords)
        assertEquals("მინუს ხუთი", (-5).kartuliWords)
        assertEquals("21-ე", 21.kartuliOrdinalShort)
        assertEquals("ცკვ", 2026.kartuliAlphabeticNumeral())
    }
}
