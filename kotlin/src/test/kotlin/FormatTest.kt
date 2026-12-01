// KartuliFormat against the shared cases in rules/tests/format.
// KartuliFormat საერთო ტესტებით rules/tests/format-იდან.

package com.lashasoft.kartulikit

import com.lashasoft.kartulikit.format.KartuliPhoneNumber
import com.lashasoft.kartulikit.format.formatted
import com.lashasoft.kartulikit.format.kartuliGrouped
import com.lashasoft.kartulikit.format.symbol
import com.lashasoft.kartulikit.numbers.KartuliMoney
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull

class FormatTest {
    private val files = CaseFiles("format")
    private val price = files.load("price", "formatPrice")
    private val grouped = files.load("grouped", "groupDigits")
    private val phone = files.load("phone-number", "phoneNumber")

    @TestFactory
    fun formattedPrice() = price.tests { c ->
        val input = c.input.jsonObject
        val money = KartuliMoney.fromMinorUnits(
            input.getValue("minorUnits").long,
            KartuliMoney.Currency.valueOf(input.getValue("currency").string.uppercase()),
        )
        assertEquals(c.expected.string, money.formatted(alwaysShowsMinor = c.optionBool("alwaysShowsMinor") ?: false))
    }

    @TestFactory
    fun kartuliGrouped() = grouped.tests { c ->
        assertEquals(c.expected.string, c.input.long.kartuliGrouped)
        if (c.input.long in Int.MIN_VALUE..Int.MAX_VALUE) assertEquals(c.expected.string, c.input.long.toInt().kartuliGrouped)
    }

    @TestFactory
    fun phoneNumber() = phone.tests { c ->
        val number = KartuliPhoneNumber.parse(c.input.string)
        if (c.expected is JsonNull) {
            assertNull(number)
            return@tests
        }
        assertNotNull(number)
        val actual = mapOf(
            "nationalNumber" to number.nationalNumber,
            "kind" to number.kind.name.lowercase(),
            "areaCode" to number.areaCode,
            "international" to number.formatted(KartuliPhoneNumber.Style.INTERNATIONAL),
            "local" to number.formatted(KartuliPhoneNumber.Style.LOCAL),
            "e164" to number.e164,
        )
        for ((key, value) in c.expected.jsonObject) assertEquals(value.stringOrNull, actual.getValue(key), key)
        assertFalse('-' in number.formatted() || '-' in number.formatted(KartuliPhoneNumber.Style.LOCAL), "no dashes")
    }

    @Test
    fun everyCaseFileIsUsed() = files.assertAllUsed()

    @Test
    fun symbols() {
        assertEquals(listOf("₾", "$", "€"), KartuliMoney.Currency.entries.map { it.symbol })
        assertEquals("+995 555 12 34 56", KartuliPhoneNumber.parse("555 12 34 56").toString())
    }
}
