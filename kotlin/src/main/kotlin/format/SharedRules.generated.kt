// Generated from rules/data/format/*.json by kotlin/build.gradle.kts (generateRules).
// Do not edit: change the JSON and run `./gradlew generateRules` in kotlin/.
// გენერირებულია kotlin/build.gradle.kts-ით (generateRules). არ შეცვალო: შეცვალე JSON და გაუშვი `./gradlew generateRules`.

package com.lashasoft.kartulikit.format

internal object SharedRules {
    /**
     * Georgian phone numbers: 9 national digits. Mobiles start with 5; landlines with 3 or 4 (area code 32 for Tbilisi, otherwise the first 3 digits). groups: digit counts joined with spaces; never dashes. Local landlines get a leading 0.
     * ქართული ტელეფონის ნომრები: 9 ციფრი. მობილური 5-ით იწყება; სტაციონარული 3-ით ან 4-ით (თბილისის კოდი 32, სხვაგან პირველი 3 ციფრი). groups: ციფრების რაოდენობა, ჰარით გაყოფილი; ტირე არასდროს. ადგილობრივ სტაციონარულს წინ 0 ემატება.
     * Source / წყარო: Lasha 2026-11-30 (F3-F5)
     */
    val phoneNumber: Map<String, Any?> = mapOf(
        "countryCode" to "995",
        "nationalDigits" to 9,
        "mobileFirstDigits" to listOf("5"),
        "landlineFirstDigits" to listOf("3", "4"),
        "twoDigitAreaCodes" to listOf("32"),
        "localLandlinePrefix" to "0",
        "groups" to mapOf(
            "mobile" to listOf(3, 2, 2, 2),
            "landlineTwoDigitArea" to listOf(2, 1, 2, 2, 2),
            "landlineThreeDigitArea" to listOf(3, 2, 2, 2)
        ),
        "acceptedSeparators" to listOf(" ", "\u00A0", "(", ")", ".", "-")
    )

    /**
     * How prices are written: point before the minor part, no-break space between thousands and before the sign, the sign after the number for every currency.
     * როგორ იწერება ფასი: წვრილი ნაწილის წინ წერტილი, ათასებს შორის და ნიშნის წინ უწყვეტი ჰარი, ნიშანი რიცხვის შემდეგ ყველა ვალუტაში.
     * Source / წყარო: Lasha 2026-11-30 (F1, F2)
     */
    val price: Map<String, Any?> = mapOf(
        "decimalSeparator" to ".",
        "groupSeparator" to "\u00A0",
        "groupSize" to 3,
        "symbolSeparator" to "\u00A0",
        "symbolPosition" to "after",
        "symbols" to mapOf(
            "lari" to "₾",
            "dollar" to "\$",
            "euro" to "€"
        )
    )
}
