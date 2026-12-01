// KartuliDates: month and weekday names in the forms an app needs.
// KartuliDates: თვეებისა და კვირის დღეების სახელები იმ ფორმებში, რაც აპს სჭირდება.

package com.lashasoft.kartulikit.dates

import com.lashasoft.kartulikit.core.list
import com.lashasoft.kartulikit.core.string

/**
 * A month of the Gregorian calendar.
 * გრიგორიანული კალენდრის თვე.
 *
 * ```kotlin
 * KartuliMonth.NOVEMBER.name()                         // "ნოემბერი"
 * KartuliMonth.NOVEMBER.name(KartuliMonth.Form.INSIDE) // "ნოემბერში"
 * ```
 */
public enum class KartuliMonth {
    /** იანვარი */ JANUARY,
    /** თებერვალი */ FEBRUARY,
    /** მარტი */ MARCH,
    /** აპრილი */ APRIL,
    /** მაისი */ MAY,
    /** ივნისი */ JUNE,
    /** ივლისი */ JULY,
    /** აგვისტო */ AUGUST,
    /** სექტემბერი */ SEPTEMBER,
    /** ოქტომბერი */ OCTOBER,
    /** ნოემბერი */ NOVEMBER,
    /** დეკემბერი */ DECEMBER;

    /**
     * A form of a month name.
     * თვის სახელის ფორმა.
     */
    public enum class Form(internal val id: String) {
        /** ნოემბერი */ NOMINATIVE("nominative"),
        /** -ის: ნოემბრის */ GENITIVE("genitive"),
        /** -ს: ნოემბერს */ DATIVE("dative"),
        /** -ში: ნოემბერში */ INSIDE("inside"),
        /** -მდე: ნოემბრამდე */ UNTIL("until"),
        /** -დან: ნოემბრიდან */ FROM("from"),
    }

    /**
     * The name in [form].
     * სახელი [form] ფორმაში.
     */
    public fun name(form: Form = Form.NOMINATIVE): String = table[ordinal].string(form.id)

    /** The month number, 1 ... 12. / თვის ნომერი, 1 ... 12. */
    public val number: Int get() = ordinal + 1

    public companion object {
        private val table: List<Map<String, Any?>> = SharedRules.months.list("months")

        /** The month with this number (1 ... 12), or `null`. / თვე ამ ნომრით (1 ... 12), ან `null`. */
        public fun of(number: Int): KartuliMonth? = entries.getOrNull(number - 1)
    }
}

/**
 * A day of the week, Sunday first (as in Apple's Calendar).
 * კვირის დღე, კვირიდან (როგორც Apple-ის Calendar-ში).
 *
 * ```kotlin
 * KartuliWeekday.MONDAY.name()                              // "ორშაბათი"
 * KartuliWeekday.MONDAY.name(KartuliWeekday.Form.RECURRING) // "ორშაბათობით"
 * ```
 */
public enum class KartuliWeekday {
    /** კვირა */ SUNDAY,
    /** ორშაბათი */ MONDAY,
    /** სამშაბათი */ TUESDAY,
    /** ოთხშაბათი */ WEDNESDAY,
    /** ხუთშაბათი */ THURSDAY,
    /** პარასკევი */ FRIDAY,
    /** შაბათი */ SATURDAY;

    /**
     * A form of a weekday name. There is no -ში form for weekdays.
     * კვირის დღის ფორმა. -ში ფორმა კვირის დღეებს არ აქვს.
     */
    public enum class Form(internal val id: String) {
        /** ორშაბათი */ NOMINATIVE("nominative"),
        /** -ის: ორშაბათის */ GENITIVE("genitive"),
        /** -ს: ორშაბათს */ DATIVE("dative"),
        /** -ობით: ორშაბათობით (every Monday / ყოველ ორშაბათს) */ RECURRING("recurring"),
        /** -მდე: ორშაბათამდე */ UNTIL("until"),
        /** -დან: ორშაბათიდან */ FROM("from"),
    }

    /**
     * The name in [form].
     * სახელი [form] ფორმაში.
     */
    public fun name(form: Form = Form.NOMINATIVE): String = table[ordinal].string(form.id)

    public companion object {
        private val table: List<Map<String, Any?>> = SharedRules.weekdays.list("weekdays")

        /** The weekday of a `java.time.DayOfWeek`. / `java.time.DayOfWeek`-ის შესაბამისი დღე. */
        public fun of(dayOfWeek: java.time.DayOfWeek): KartuliWeekday = entries[dayOfWeek.value % 7]
    }
}
