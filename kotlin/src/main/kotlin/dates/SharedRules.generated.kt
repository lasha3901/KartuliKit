// Generated from rules/data/dates/*.json by kotlin/build.gradle.kts (generateRules).
// Do not edit: change the JSON and run `./gradlew generateRules` in kotlin/.
// გენერირებულია kotlin/build.gradle.kts-ით (generateRules). არ შეცვალო: შეცვალე JSON და გაუშვი `./gradlew generateRules`.

package com.lashasoft.kartulikit.dates

internal object SharedRules {
    /**
     * Duration units, largest first. Full style: '1 საათი, 5 წუთი და 30 წამი'; short style: '1 სთ 5 წთ 30 წმ'. The noun stays singular after a number.
     * ხანგრძლივობის ერთეულები, უდიდესიდან. სრული: „1 საათი, 5 წუთი და 30 წამი“; მოკლე: „1 სთ 5 წთ 30 წმ“. რიცხვის შემდეგ სახელი მხოლობითშია.
     * Source / წყარო: Lasha 2026-11-30 (D5)
     */
    val duration: Map<String, Any?> = mapOf(
        "joiner" to "და",
        "units" to listOf(
            mapOf(
                "id" to "day",
                "seconds" to 86400,
                "full" to "დღე",
                "short" to "დღ"
            ),
            mapOf(
                "id" to "hour",
                "seconds" to 3600,
                "full" to "საათი",
                "short" to "სთ"
            ),
            mapOf(
                "id" to "minute",
                "seconds" to 60,
                "full" to "წუთი",
                "short" to "წთ"
            ),
            mapOf(
                "id" to "second",
                "seconds" to 1,
                "full" to "წამი",
                "short" to "წმ"
            )
        )
    )

    /**
     * Month names, January first, in the forms an app needs. Vowel-losing stems are listed, never guessed.
     * თვეების სახელები, იანვრიდან, იმ ფორმებში, რაც აპს სჭირდება. ხმოვანდაკარგული ფუძეები ჩამოწერილია და არა გამოცნობილი.
     * Source / წყარო: Lasha 2026-11-30 (D2)
     */
    val months: Map<String, Any?> = mapOf(
        "months" to listOf(
            mapOf(
                "id" to "january",
                "nominative" to "იანვარი",
                "genitive" to "იანვრის",
                "dative" to "იანვარს",
                "inside" to "იანვარში",
                "until" to "იანვრამდე",
                "from" to "იანვრიდან"
            ),
            mapOf(
                "id" to "february",
                "nominative" to "თებერვალი",
                "genitive" to "თებერვლის",
                "dative" to "თებერვალს",
                "inside" to "თებერვალში",
                "until" to "თებერვლამდე",
                "from" to "თებერვლიდან"
            ),
            mapOf(
                "id" to "march",
                "nominative" to "მარტი",
                "genitive" to "მარტის",
                "dative" to "მარტს",
                "inside" to "მარტში",
                "until" to "მარტამდე",
                "from" to "მარტიდან"
            ),
            mapOf(
                "id" to "april",
                "nominative" to "აპრილი",
                "genitive" to "აპრილის",
                "dative" to "აპრილს",
                "inside" to "აპრილში",
                "until" to "აპრილამდე",
                "from" to "აპრილიდან"
            ),
            mapOf(
                "id" to "may",
                "nominative" to "მაისი",
                "genitive" to "მაისის",
                "dative" to "მაისს",
                "inside" to "მაისში",
                "until" to "მაისამდე",
                "from" to "მაისიდან"
            ),
            mapOf(
                "id" to "june",
                "nominative" to "ივნისი",
                "genitive" to "ივნისის",
                "dative" to "ივნისს",
                "inside" to "ივნისში",
                "until" to "ივნისამდე",
                "from" to "ივნისიდან"
            ),
            mapOf(
                "id" to "july",
                "nominative" to "ივლისი",
                "genitive" to "ივლისის",
                "dative" to "ივლისს",
                "inside" to "ივლისში",
                "until" to "ივლისამდე",
                "from" to "ივლისიდან"
            ),
            mapOf(
                "id" to "august",
                "nominative" to "აგვისტო",
                "genitive" to "აგვისტოს",
                "dative" to "აგვისტოს",
                "inside" to "აგვისტოში",
                "until" to "აგვისტომდე",
                "from" to "აგვისტოდან"
            ),
            mapOf(
                "id" to "september",
                "nominative" to "სექტემბერი",
                "genitive" to "სექტემბრის",
                "dative" to "სექტემბერს",
                "inside" to "სექტემბერში",
                "until" to "სექტემბრამდე",
                "from" to "სექტემბრიდან"
            ),
            mapOf(
                "id" to "october",
                "nominative" to "ოქტომბერი",
                "genitive" to "ოქტომბრის",
                "dative" to "ოქტომბერს",
                "inside" to "ოქტომბერში",
                "until" to "ოქტომბრამდე",
                "from" to "ოქტომბრიდან"
            ),
            mapOf(
                "id" to "november",
                "nominative" to "ნოემბერი",
                "genitive" to "ნოემბრის",
                "dative" to "ნოემბერს",
                "inside" to "ნოემბერში",
                "until" to "ნოემბრამდე",
                "from" to "ნოემბრიდან"
            ),
            mapOf(
                "id" to "december",
                "nominative" to "დეკემბერი",
                "genitive" to "დეკემბრის",
                "dative" to "დეკემბერს",
                "inside" to "დეკემბერში",
                "until" to "დეკემბრამდე",
                "from" to "დეკემბრიდან"
            )
        )
    )

    /**
     * Words for relative time. A number phrase is '<number> <past> წინ' or '<number> <future>'. Under 24 hours minutes and hours count; from 24 hours calendar days; 3-6 days are days, 7+ days are weeks (days / 7); then months, then years.
     * ფარდობითი დროის სიტყვები. რიცხვიანი ფრაზა: '<რიცხვი> <past> წინ' ან '<რიცხვი> <future>'. 24 საათამდე წუთები და საათები ითვლება; 24 საათიდან კალენდარული დღეები; 3-6 დღე - დღეები, 7+ დღე - კვირები (დღეები / 7); მერე თვეები, მერე წლები.
     * Source / წყარო: Lasha 2026-11-30 (D4)
     */
    val relativeTime: Map<String, Any?> = mapOf(
        "ago" to "წინ",
        "underAMinute" to mapOf(
            "past" to "ახლახან",
            "future" to "ახლავე"
        ),
        "oneDay" to mapOf(
            "past" to "გუშინ",
            "future" to "ხვალ"
        ),
        "twoDays" to mapOf(
            "past" to "გუშინწინ",
            "future" to "ზეგ"
        ),
        "units" to mapOf(
            "minute" to mapOf(
                "past" to "წუთის",
                "future" to "წუთში"
            ),
            "hour" to mapOf(
                "past" to "საათის",
                "future" to "საათში"
            ),
            "day" to mapOf(
                "past" to "დღის",
                "future" to "დღეში"
            ),
            "week" to mapOf(
                "past" to "კვირის",
                "future" to "კვირაში"
            ),
            "month" to mapOf(
                "past" to "თვის",
                "future" to "თვეში"
            ),
            "year" to mapOf(
                "past" to "წლის",
                "future" to "წელიწადში"
            )
        )
    )

    /**
     * Weekday names, Sunday first (as in Apple's Calendar), in the forms an app needs. Weekdays have no -ში form.
     * კვირის დღეები, კვირიდან (როგორც Apple-ის Calendar-ში), იმ ფორმებში, რაც აპს სჭირდება. -ში ფორმა არ აქვს.
     * Source / წყარო: Lasha 2026-11-30 (D3)
     */
    val weekdays: Map<String, Any?> = mapOf(
        "weekdays" to listOf(
            mapOf(
                "id" to "sunday",
                "nominative" to "კვირა",
                "genitive" to "კვირის",
                "dative" to "კვირას",
                "recurring" to "კვირაობით",
                "until" to "კვირამდე",
                "from" to "კვირიდან"
            ),
            mapOf(
                "id" to "monday",
                "nominative" to "ორშაბათი",
                "genitive" to "ორშაბათის",
                "dative" to "ორშაბათს",
                "recurring" to "ორშაბათობით",
                "until" to "ორშაბათამდე",
                "from" to "ორშაბათიდან"
            ),
            mapOf(
                "id" to "tuesday",
                "nominative" to "სამშაბათი",
                "genitive" to "სამშაბათის",
                "dative" to "სამშაბათს",
                "recurring" to "სამშაბათობით",
                "until" to "სამშაბათამდე",
                "from" to "სამშაბათიდან"
            ),
            mapOf(
                "id" to "wednesday",
                "nominative" to "ოთხშაბათი",
                "genitive" to "ოთხშაბათის",
                "dative" to "ოთხშაბათს",
                "recurring" to "ოთხშაბათობით",
                "until" to "ოთხშაბათამდე",
                "from" to "ოთხშაბათიდან"
            ),
            mapOf(
                "id" to "thursday",
                "nominative" to "ხუთშაბათი",
                "genitive" to "ხუთშაბათის",
                "dative" to "ხუთშაბათს",
                "recurring" to "ხუთშაბათობით",
                "until" to "ხუთშაბათამდე",
                "from" to "ხუთშაბათიდან"
            ),
            mapOf(
                "id" to "friday",
                "nominative" to "პარასკევი",
                "genitive" to "პარასკევის",
                "dative" to "პარასკევს",
                "recurring" to "პარასკევობით",
                "until" to "პარასკევამდე",
                "from" to "პარასკევიდან"
            ),
            mapOf(
                "id" to "saturday",
                "nominative" to "შაბათი",
                "genitive" to "შაბათის",
                "dative" to "შაბათს",
                "recurring" to "შაბათობით",
                "until" to "შაბათამდე",
                "from" to "შაბათიდან"
            )
        )
    )
}
