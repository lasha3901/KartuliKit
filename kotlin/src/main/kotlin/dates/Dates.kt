// KartuliDates: „2026 წლის 30 ნოემბერი“, 24-hour time, relative time, durations.
// Dates are `java.time.Instant`s (Android: API 26+, or core library desugaring on older versions).
// KartuliDates: თარიღი, 24-საათიანი დრო, ფარდობითი დრო, ხანგრძლივობა.
// თარიღები `java.time.Instant`-ია (Android: API 26+, ან ძველ ვერსიებზე core library desugaring).

package com.lashasoft.kartulikit.dates

import com.lashasoft.kartulikit.core.list
import com.lashasoft.kartulikit.core.map
import com.lashasoft.kartulikit.core.string
import com.lashasoft.kartulikit.numbers.KartuliNumberStyle
import com.lashasoft.kartulikit.numbers.kartuliWords
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZonedDateTime
import java.time.temporal.ChronoUnit

private fun twoDigits(value: Int) = value.toString().padStart(2, '0')

/**
 * The month of the date in [timeZone].
 * თარიღის თვე [timeZone]-ში.
 */
public fun Instant.kartuliMonth(timeZone: ZoneId = ZoneId.systemDefault()): KartuliMonth =
    KartuliMonth.entries[atZone(timeZone).monthValue - 1]

/**
 * The weekday of the date in [timeZone].
 * თარიღის კვირის დღე [timeZone]-ში.
 */
public fun Instant.kartuliWeekday(timeZone: ZoneId = ZoneId.systemDefault()): KartuliWeekday =
    KartuliWeekday.of(atZone(timeZone).dayOfWeek)

/**
 * The 24-hour time, `HH:mm`, no AM/PM: „09:05“.
 * 24-საათიანი დრო, `HH:mm`, AM/PM-ის გარეშე: „09:05“.
 */
public fun Instant.kartuliTime(timeZone: ZoneId = ZoneId.systemDefault()): String {
    val local = atZone(timeZone)
    return "${twoDigits(local.hour)}:${twoDigits(local.minute)}"
}

/**
 * How a date is written.
 * როგორ იწერება თარიღი.
 */
public enum class KartuliDateStyle {
    /** „2026 წლის 30 ნოემბერი“ (default / ნაგულისხმევი) */
    LONG,

    /** „30 ნოემბერი, 2026“ */
    DAY_MONTH_YEAR,
}

/**
 * The date in Georgian, with the time after a comma if [includesTime] is `true`.
 * თარიღი ქართულად; [includesTime]-ით დრო მძიმის შემდეგ.
 *
 * ```kotlin
 * date.kartuliFormatted()                                       // "2026 წლის 30 ნოემბერი"
 * date.kartuliFormatted(style = KartuliDateStyle.DAY_MONTH_YEAR) // "30 ნოემბერი, 2026"
 * date.kartuliFormatted(includesTime = true)                    // "2026 წლის 30 ნოემბერი, 14:30"
 * ```
 */
public fun Instant.kartuliFormatted(
    style: KartuliDateStyle = KartuliDateStyle.LONG,
    includesTime: Boolean = false,
    timeZone: ZoneId = ZoneId.systemDefault(),
): String {
    val local = atZone(timeZone)
    val month = KartuliMonth.entries[local.monthValue - 1].name()
    var text = when (style) {
        KartuliDateStyle.LONG -> "${local.year} წლის ${local.dayOfMonth} $month"
        KartuliDateStyle.DAY_MONTH_YEAR -> "${local.dayOfMonth} $month, ${local.year}"
    }
    if (includesTime) text += ", ${twoDigits(local.hour)}:${twoDigits(local.minute)}"
    return text
}

private val relative = SharedRules.relativeTime

/** Whole years, then whole months from [from] to [to] (`from` ≤ `to`), like Foundation's Calendar. */
private fun yearsAndMonths(from: LocalDate, to: LocalDate): Pair<Int, Int> {
    // plusMonths keeps the day, or uses the last day of a shorter month.
    // plusMonths დღეს ინარჩუნებს, ან უფრო მოკლე თვის ბოლო დღეს იღებს.
    var total = (to.year - from.year) * 12 + (to.monthValue - from.monthValue)
    while (total > 0 && from.plusMonths(total.toLong()).isAfter(to)) total--
    return Pair(total / 12, total % 12)
}

/**
 * How long before or after [to] (default: now) the date is: „5 წუთის წინ“, „ხვალ“, „2 წელიწადში“.
 * Under 24 hours minutes and hours count; from 24 hours calendar days in [timeZone]. With
 * [KartuliNumberStyle.WORDS] numbers are words, and in the future a number word drops its final ი („ორ წელიწადში“).
 * რამდენი ხნით ადრე ან გვიან არის თარიღი [to]-სთან (ნაგულისხმევად - ახლა) შედარებით. 24 საათამდე წუთები და
 * საათები ითვლება; 24 საათიდან კალენდარული დღეები [timeZone]-ში. [KartuliNumberStyle.WORDS]-ით რიცხვები
 * სიტყვებია, მომავალში რიცხვის სიტყვას ბოლო ი ეკვეცება („ორ წელიწადში“).
 *
 * ```kotlin
 * fiveMinutesAgo.kartuliRelative()                                // "5 წუთის წინ"
 * fiveMinutesAgo.kartuliRelative(numbers = KartuliNumberStyle.WORDS) // "ხუთი წუთის წინ"
 * inTwoYears.kartuliRelative(numbers = KartuliNumberStyle.WORDS)     // "ორ წელიწადში"
 * ```
 */
public fun Instant.kartuliRelative(
    to: Instant = Instant.now(),
    numbers: KartuliNumberStyle = KartuliNumberStyle.DIGITS,
    timeZone: ZoneId = ZoneId.systemDefault(),
): String {
    val millis = toEpochMilli() - to.toEpochMilli()
    val past = millis < 0
    val distance = Math.abs(millis) / 1000.0

    fun number(value: Int): String {
        if (numbers != KartuliNumberStyle.WORDS) return value.toString()
        val words = value.kartuliWords
        // Future: the number loses its final ი before -ში. / მომავალი: -ში-ს წინ ბოლო ი ეკვეცება.
        return if (!past && words.endsWith("ი")) words.dropLast(1) else words
    }

    fun pick(key: String) = relative.map(key).string(if (past) "past" else "future")
    fun phrase(value: Int, unit: String): String {
        val words = relative.map("units").map(unit)
        return "${number(value)} " + if (past) "${words.string("past")} ${relative.string("ago")}" else words.string("future")
    }

    if (distance < 60) return pick("underAMinute")
    if (distance < 3600) return phrase((distance / 60).toInt(), "minute")
    if (distance < 86_400) return phrase((distance / 3600).toInt(), "hour")
    val a: ZonedDateTime = (if (past) this else to).atZone(timeZone)
    val b: ZonedDateTime = (if (past) to else this).atZone(timeZone)
    val (years, months) = yearsAndMonths(a.toLocalDate(), b.toLocalDate())
    if (years >= 1) return phrase(years, "year")
    if (months >= 1) return phrase(months, "month")
    val days = maxOf(1L, ChronoUnit.DAYS.between(a.toLocalDate(), b.toLocalDate())).toInt()
    if (days == 1) return pick("oneDay")
    if (days == 2) return pick("twoDays")
    if (days < 7) return phrase(days, "day")
    return phrase(days / 7, "week")
}

/**
 * How a duration is written.
 * როგორ იწერება ხანგრძლივობა.
 */
public enum class KartuliDurationStyle {
    /** „1 საათი, 5 წუთი და 30 წამი“ (default / ნაგულისხმევი) */
    FULL,

    /** „1 სთ 5 წთ 30 წმ“ */
    SHORT,
}

/**
 * [seconds] as days, hours, minutes and seconds; zero parts are left out, the sign and fractions are dropped.
 * [seconds] დღეებად, საათებად, წუთებად და წამებად; ნულოვანი ნაწილები, ნიშანი და წილადი გამოტოვებულია.
 *
 * ```kotlin
 * kartuliDuration(3930.0) // "1 საათი, 5 წუთი და 30 წამი"
 * kartuliDuration(3930.0, KartuliDurationStyle.SHORT) // "1 სთ 5 წთ 30 წმ"
 * ```
 */
public fun kartuliDuration(seconds: Double, style: KartuliDurationStyle = KartuliDurationStyle.FULL): String =
    kartuliDuration(if (seconds.isFinite()) Math.abs(seconds).toLong() else 0L, style)

/**
 * [seconds] as days, hours, minutes and seconds: `kartuliDuration(3930)` is „1 საათი, 5 წუთი და 30 წამი“.
 * [seconds] დღეებად, საათებად, წუთებად და წამებად.
 */
public fun kartuliDuration(seconds: Long, style: KartuliDurationStyle = KartuliDurationStyle.FULL): String {
    val duration = SharedRules.duration
    var rest = Math.abs(seconds)
    val units = duration.list<Map<String, Any?>>("units").map { unit ->
        val size = (unit["seconds"] as Number).toLong()
        val value = rest / size
        rest %= size
        Triple(value, unit.string("full"), unit.string("short"))
    }
    val parts = units.filter { it.first > 0 }.ifEmpty { listOf(units.last()) }
    if (style == KartuliDurationStyle.SHORT) return parts.joinToString(" ") { "${it.first} ${it.third}" }
    val words = parts.map { "${it.first} ${it.second}" }
    if (words.size == 1) return words[0]
    return "${words.dropLast(1).joinToString(", ")} ${duration.string("joiner")} ${words.last()}"
}
