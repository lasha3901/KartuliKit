// KartuliFormat: prices „1 234.50 ₾“.
// KartuliFormat: ფასები „1 234.50 ₾“.

package com.lashasoft.kartulikit.format

import com.lashasoft.kartulikit.core.int
import com.lashasoft.kartulikit.core.map
import com.lashasoft.kartulikit.core.string
import com.lashasoft.kartulikit.numbers.KartuliMoney

private val price = SharedRules.price

/**
 * The sign of the currency: ₾, $, €.
 * ვალუტის ნიშანი: ₾, $, €.
 */
public val KartuliMoney.Currency.symbol: String get() = price.map("symbols").string(name.lowercase())

/**
 * The number with thousands separated by a no-break space (U+00A0): „1 234 567“.
 * რიცხვი ათასებით, უწყვეტი ჰარით (U+00A0) გაყოფილი: „1 234 567“.
 */
public val Long.kartuliGrouped: String
    get() {
        val digits = if (this < 0) toString().drop(1) else toString()
        val size = price.int("groupSize")
        val separator = price.string("groupSeparator")
        val result = StringBuilder()
        if (this < 0) result.append('-')
        for ((i, digit) in digits.withIndex()) {
            if (i > 0 && (digits.length - i) % size == 0) result.append(separator)
            result.append(digit)
        }
        return result.toString()
    }

/**
 * The number with thousands separated by a no-break space (U+00A0): „1 234 567“.
 * რიცხვი ათასებით, უწყვეტი ჰარით (U+00A0) გაყოფილი: „1 234 567“.
 */
public val Int.kartuliGrouped: String get() = toLong().kartuliGrouped

/**
 * The amount as a price: „1 234.50 ₾“ (point, no-break spaces, sign after). A whole amount has no minor part
 * („5 ₾“) unless [alwaysShowsMinor] is `true` („5.00 ₾“).
 * თანხა ფასად: „1 234.50 ₾“ (წერტილი, უწყვეტი ჰარები, ნიშანი ბოლოს). მთელ თანხას წვრილი ნაწილი
 * არ აქვს („5 ₾“), თუ [alwaysShowsMinor] არ არის `true` („5.00 ₾“).
 *
 * ```kotlin
 * KartuliMoney(1234, 50, KartuliMoney.Currency.LARI).formatted() // "1 234.50 ₾"
 * KartuliMoney(5, 0, KartuliMoney.Currency.LARI).formatted(alwaysShowsMinor = true) // "5.00 ₾"
 * ```
 */
public fun KartuliMoney.formatted(alwaysShowsMinor: Boolean = false): String {
    val text = StringBuilder()
    if (minorUnits < 0) text.append('-')
    text.append(major.kartuliGrouped)
    if (minor != 0 || alwaysShowsMinor) text.append(price.string("decimalSeparator")).append(minor.toString().padStart(2, '0'))
    return text.append(price.string("symbolSeparator")).append(currency.symbol).toString()
}
