// KartuliDates against the shared cases in rules/tests/dates.
// KartuliDates საერთო ტესტებით rules/tests/dates-იდან.

package com.lashasoft.kartulikit

import com.lashasoft.kartulikit.dates.KartuliDateStyle
import com.lashasoft.kartulikit.dates.KartuliDurationStyle
import com.lashasoft.kartulikit.dates.KartuliMonth
import com.lashasoft.kartulikit.dates.KartuliWeekday
import com.lashasoft.kartulikit.dates.kartuliDuration
import com.lashasoft.kartulikit.dates.kartuliFormatted
import com.lashasoft.kartulikit.dates.kartuliMonth
import com.lashasoft.kartulikit.dates.kartuliRelative
import com.lashasoft.kartulikit.dates.kartuliTime
import com.lashasoft.kartulikit.dates.kartuliWeekday
import com.lashasoft.kartulikit.numbers.KartuliNumberStyle
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import java.time.Instant
import java.time.LocalDateTime
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import kotlin.test.assertEquals

/** The moment of a local time "yyyy-MM-dd HH:mm[:ss]" in [zone]. / ადგილობრივი დროის მომენტი. */
fun localDate(text: String, zone: ZoneId): Instant =
    LocalDateTime.parse(text, DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm[:ss]")).atZone(zone).toInstant()

class DatesTest {
    private val files = CaseFiles("dates")
    private val monthName = files.load("month-name", "monthName")
    private val weekdayName = files.load("weekday-name", "weekdayName")
    private val formatDate = files.load("format-date", "formatDate")
    private val formatTime = files.load("format-time", "formatTime")
    private val relative = files.load("relative-time", "relativeTime")
    private val duration = files.load("duration", "duration")

    private fun zone(c: Case) = ZoneId.of(c.input.jsonObject.getValue("timeZone").string)
    private fun date(c: Case, key: String = "date") = localDate(c.input.jsonObject.getValue(key).string, zone(c))

    @TestFactory
    fun monthName() = monthName.tests { c ->
        val month = KartuliMonth.valueOf(c.input.string.uppercase())
        assertEquals(c.expected.string, month.name(KartuliMonth.Form.valueOf(c.optionString("form")!!.uppercase())))
    }

    @TestFactory
    fun weekdayName() = weekdayName.tests { c ->
        val weekday = KartuliWeekday.valueOf(c.input.string.uppercase())
        assertEquals(c.expected.string, weekday.name(KartuliWeekday.Form.valueOf(c.optionString("form")!!.uppercase())))
    }

    @TestFactory
    fun kartuliFormatted() = formatDate.tests { c ->
        val style = c.optionString("style")?.let { KartuliDateStyle.valueOf(constantName(it)) } ?: KartuliDateStyle.LONG
        val text = date(c).kartuliFormatted(style, includesTime = c.optionBool("includesTime") ?: false, timeZone = zone(c))
        assertEquals(c.expected.string, text)
    }

    @TestFactory
    fun kartuliTime() = formatTime.tests { c -> assertEquals(c.expected.string, date(c).kartuliTime(zone(c))) }

    @TestFactory
    fun kartuliRelative() = relative.tests { c ->
        val numbers = c.optionString("numbers")?.let { KartuliNumberStyle.valueOf(it.uppercase()) } ?: KartuliNumberStyle.DIGITS
        assertEquals(c.expected.string, date(c).kartuliRelative(to = date(c, "reference"), numbers = numbers, timeZone = zone(c)))
    }

    @TestFactory
    fun kartuliDuration() = duration.tests { c ->
        val style = c.optionString("style")?.let { KartuliDurationStyle.valueOf(it.uppercase()) } ?: KartuliDurationStyle.FULL
        assertEquals(c.expected.string, kartuliDuration(c.input.jsonPrimitive.content.toDouble(), style))
        if (c.input.jsonPrimitive.content.toLongOrNull() != null) assertEquals(c.expected.string, kartuliDuration(c.input.long, style))
    }

    @Test
    fun everyCaseFileIsUsed() = files.assertAllUsed()

    // Kotlin-only checks. / მხოლოდ Kotlin-ის შემოწმებები.

    @Test
    fun monthAndWeekdayInATimeZone() {
        // 2026-11-30 22:30 UTC is 2026-12-01 02:30 in Tbilisi (UTC+4), a Tuesday.
        val date = Instant.parse("2026-11-30T22:30:00Z")
        assertEquals(KartuliMonth.DECEMBER, date.kartuliMonth(ZoneId.of("Asia/Tbilisi")))
        assertEquals(KartuliWeekday.TUESDAY, date.kartuliWeekday(ZoneId.of("Asia/Tbilisi")))
        assertEquals(KartuliMonth.NOVEMBER, date.kartuliMonth(ZoneId.of("UTC")))
        assertEquals(KartuliWeekday.MONDAY, date.kartuliWeekday(ZoneId.of("UTC")))
        assertEquals(KartuliMonth.NOVEMBER, KartuliMonth.of(11))
        assertEquals("ნოემბერი", KartuliMonth.NOVEMBER.name())
        assertEquals("NOVEMBER", KartuliMonth.NOVEMBER.name)
        assertEquals("1 საათი, 5 წუთი და 30 წამი", kartuliDuration(3930))
    }
}
