// KartuliFormat: Georgian phone numbers „+995 555 12 34 56“.
// KartuliFormat: ქართული ტელეფონის ნომრები „+995 555 12 34 56“.

package com.lashasoft.kartulikit.format

import com.lashasoft.kartulikit.core.int
import com.lashasoft.kartulikit.core.list
import com.lashasoft.kartulikit.core.map
import com.lashasoft.kartulikit.core.string

private val rules = SharedRules.phoneNumber
private val country = rules.string("countryCode")
private val nationalDigits = rules.int("nationalDigits")
private val separators: Set<Char> = rules.list<String>("acceptedSeparators").map { it[0] }.toSet()
private val mobileFirst: List<String> = rules.list("mobileFirstDigits")
private val landlineFirst: List<String> = rules.list("landlineFirstDigits")
private val twoDigitAreaCodes: List<String> = rules.list("twoDigitAreaCodes")
private val localPrefix = rules.string("localLandlinePrefix")

/**
 * A Georgian phone number (9 national digits). Input may have +995, 995 or 00995, spaces, no-break spaces,
 * dashes, brackets and dots; output never has dashes.
 * ქართული ტელეფონის ნომერი (9 ციფრი). input-ში შეიძლება იყოს +995, 995 ან 00995, ჰარები, უწყვეტი ჰარები,
 * ტირეები, ფრჩხილები და წერტილები; გამოსავალში ტირე არასდროს არის.
 *
 * ```kotlin
 * KartuliPhoneNumber.parse("555-12-34-56")?.formatted() // "+995 555 12 34 56"
 * KartuliPhoneNumber.parse("0322123456")?.formatted(KartuliPhoneNumber.Style.LOCAL) // "032 2 12 34 56"
 * ```
 *
 * @property nationalNumber The 9 national digits: „555123456“. / 9 ეროვნული ციფრი.
 * @property kind Mobile or landline. / მობილური ან სტაციონარული.
 * @property areaCode „32“ for Tbilisi, otherwise 3 digits; `null` for mobiles. / თბილისისთვის „32“; მობილურს `null`.
 */
public class KartuliPhoneNumber private constructor(
    public val nationalNumber: String,
    public val kind: Kind,
    public val areaCode: String?,
) {
    /** Mobile or landline. / მობილური ან სტაციონარული. */
    public enum class Kind {
        /** 5XX XX XX XX */
        MOBILE,

        /** 32 2 XX XX XX, 422 XX XX XX */
        LANDLINE,
    }

    /** How the number is written. / როგორ იწერება ნომერი. */
    public enum class Style {
        /** „+995 555 12 34 56“, „+995 32 2 12 34 56“ */
        INTERNATIONAL,

        /** „555 12 34 56“, „032 2 12 34 56“ */
        LOCAL,
    }

    /**
     * The number with spaces, never dashes.
     * ნომერი ჰარებით, ტირეების გარეშე.
     */
    public fun formatted(style: Style = Style.INTERNATIONAL): String {
        val groups = rules.map("groups")
        val sizes: List<Number> = when {
            kind == Kind.MOBILE -> groups.list("mobile")
            areaCode?.length == 2 -> groups.list("landlineTwoDigitArea")
            else -> groups.list("landlineThreeDigitArea")
        }
        var index = 0
        val body = sizes.joinToString(" ") { size ->
            nationalNumber.substring(index, index + size.toInt()).also { index += size.toInt() }
        }
        return when {
            style == Style.INTERNATIONAL -> "+$country $body"
            kind == Kind.LANDLINE -> localPrefix + body
            else -> body
        }
    }

    /** „+995555123456“: for links (`tel:`) and APIs. / ბმულებისა (`tel:`) და API-სთვის. */
    public val e164: String get() = "+$country$nationalNumber"

    override fun toString(): String = formatted()

    override fun equals(other: Any?): Boolean = other is KartuliPhoneNumber && other.nationalNumber == nationalNumber

    override fun hashCode(): Int = nationalNumber.hashCode()

    public companion object {
        /**
         * Reads the text as a Georgian phone number, or `null` if it is not one.
         * კითხულობს ტექსტს ქართულ ტელეფონის ნომრად, ან `null`, თუ ასეთი არ არის.
         */
        public fun parse(text: CharSequence): KartuliPhoneNumber? {
            val collected = StringBuilder()
            var sawPlus = false
            for (character in text) {
                when {
                    character in '0'..'9' -> collected.append(character)
                    character == '+' && collected.isEmpty() && !sawPlus -> sawPlus = true
                    character !in separators -> return null
                }
            }
            var digits = collected.toString()
            if (digits.startsWith("00$country")) {
                if (sawPlus) return null
                digits = digits.drop(2 + country.length)
            } else if (digits.startsWith(country) && digits.length == country.length + nationalDigits) {
                digits = digits.drop(country.length)
            } else if (sawPlus) {
                return null
            }
            if (digits.length == nationalDigits + localPrefix.length && digits.startsWith(localPrefix) &&
                digits[localPrefix.length].toString() in landlineFirst
            ) {
                digits = digits.drop(localPrefix.length)
            }
            if (digits.length != nationalDigits) return null
            val first = digits.take(1)
            if (first in mobileFirst) return KartuliPhoneNumber(digits, Kind.MOBILE, null)
            if (first in landlineFirst) {
                val area = twoDigitAreaCodes.firstOrNull { digits.startsWith(it) } ?: digits.take(3)
                return KartuliPhoneNumber(digits, Kind.LANDLINE, area)
            }
            return null
        }
    }
}
