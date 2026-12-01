// KartuliNumbers: an amount of money in Georgian words.
// KartuliNumbers: თანხა ქართული სიტყვებით.

package com.lashasoft.kartulikit.numbers

import com.lashasoft.kartulikit.core.map
import com.lashasoft.kartulikit.core.string

/**
 * An amount of money, stored in minor units (100 = 1.00), that can be said in Georgian words.
 * თანხა წვრილ ერთეულებში (100 = 1.00), რომელიც ქართული სიტყვებით ითქმის.
 *
 * ```kotlin
 * KartuliMoney(5, 30, KartuliMoney.Currency.LARI).words() // "ხუთი ლარი და ოცდაათი თეთრი"
 * KartuliMoney.fromMinorUnits(-30, KartuliMoney.Currency.LARI).words() // "მინუს ოცდაათი თეთრი"
 * ```
 *
 * @property minorUnits The amount in minor units: 530 is 5.30. / თანხა წვრილ ერთეულებში: 530 არის 5.30.
 * @property currency The currency. / ვალუტა.
 */
public class KartuliMoney private constructor(
    public val minorUnits: Long,
    public val currency: Currency,
) {
    /**
     * [major] whole units and [minor] (0...99) minor units; a negative [major] makes the whole amount negative.
     * [major] მთელი ერთეული და [minor] (0...99) წვრილი; უარყოფითი [major] მთელ თანხას უარყოფითს ხდის.
     *
     * @throws IllegalArgumentException if [minor] is not 0...99. / თუ [minor] არ არის 0...99.
     */
    public constructor(major: Long, minor: Int = 0, currency: Currency) :
        this(if (major < 0) major * 100 - checkMinor(minor) else major * 100 + checkMinor(minor), currency)

    /**
     * A currency with Georgian unit names. All have 100 minor units.
     * ვალუტა ქართული ერთეულების სახელებით. ყველას აქვს 100 წვრილი ერთეული.
     */
    public enum class Currency(internal val id: String) {
        /** ლარი, თეთრი (₾) */
        LARI("lari"),

        /** დოლარი, ცენტი ($) */
        DOLLAR("dollar"),

        /** ევრო, ცენტი (€) */
        EURO("euro");

        /** ლარი, დოლარი, ევრო */
        public val majorUnitName: String get() = names.map(id).string("major")

        /** თეთრი, ცენტი */
        public val minorUnitName: String get() = names.map(id).string("minor")

        private companion object {
            val names = SharedRules.money.map("currencies")
        }
    }

    /** Whole units, without the sign. / მთელი ერთეულები, ნიშნის გარეშე. */
    public val major: Long get() = Math.abs(minorUnits) / 100

    /** Minor units 0...99, without the sign. / წვრილი ერთეულები 0...99, ნიშნის გარეშე. */
    public val minor: Int get() = (Math.abs(minorUnits) % 100).toInt()

    /**
     * The amount in words. A zero part is omitted unless asked for; the noun stays singular (ხუთი ლარი).
     * `null` when the amount is too large for words.
     * თანხა სიტყვებით. ნულოვანი ნაწილი გამოტოვებულია, თუ არ ითხოვ; სახელი მხოლობითშია (ხუთი ლარი).
     * `null`, თუ თანხა სიტყვებისთვის ძალიან დიდია.
     *
     * @param includeZeroMajor „ნული ლარი და ოცდაათი თეთრი“ instead of „ოცდაათი თეთრი“.
     * @param includeZeroMinor „ხუთი ლარი და ნული თეთრი“ instead of „ხუთი ლარი“.
     */
    public fun words(includeZeroMajor: Boolean = false, includeZeroMinor: Boolean = false): String? {
        val majorWords = major.kartuliWords ?: return null
        val minorWords = minor.kartuliWords
        val parts = ArrayList<String>(2)
        if (major != 0L || includeZeroMajor || minor == 0) parts.add("$majorWords ${currency.majorUnitName}")
        if (minor != 0 || includeZeroMinor) parts.add("$minorWords ${currency.minorUnitName}")
        val text = parts.joinToString(" ${SharedRules.money.string("joiner")} ")
        return if (minorUnits < 0) "$minusWord $text" else text
    }

    override fun equals(other: Any?): Boolean =
        other is KartuliMoney && other.minorUnits == minorUnits && other.currency == currency

    override fun hashCode(): Int = 31 * minorUnits.hashCode() + currency.hashCode()

    override fun toString(): String = "KartuliMoney(minorUnits=$minorUnits, currency=$currency)"

    public companion object {
        /**
         * An amount from minor units: 530 is 5.30, -30 is minus 30 tetri.
         * თანხა წვრილი ერთეულებიდან: 530 არის 5.30, -30 არის მინუს 30 თეთრი.
         */
        public fun fromMinorUnits(minorUnits: Long, currency: Currency): KartuliMoney =
            KartuliMoney(minorUnits, currency)

        private fun checkMinor(minor: Int): Int {
            require(minor in 0..99) { "minor must be 0...99 / minor უნდა იყოს 0...99" }
            return minor
        }
    }
}
