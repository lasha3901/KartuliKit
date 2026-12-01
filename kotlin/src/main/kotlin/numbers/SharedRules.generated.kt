// Generated from rules/data/numbers/*.json by kotlin/build.gradle.kts (generateRules).
// Do not edit: change the JSON and run `./gradlew generateRules` in kotlin/.
// გენერირებულია kotlin/build.gradle.kts-ით (generateRules). არ შეცვალო: შეცვალე JSON და გაუშვი `./gradlew generateRules`.

package com.lashasoft.kartulikit.numbers

internal object SharedRules {
    /**
     * Old Georgian alphabetic numerals in Mkhedruli: index 0 is 1, 10, 100 or 1000. Values are added: 2026 = ც + კ + ვ. 10 000 is ჵ. No karagma.
     * ძველი ქართული ანბანური რიცხვები მხედრულით: ინდექსი 0 არის 1, 10, 100 ან 1000. მნიშვნელობები იკრიბება: 2026 = ც + კ + ვ. 10 000 არის ჵ. ქარაგმის გარეშე.
     * Source / წყარო: Lasha 2026-11-29
     */
    val alphabeticNumerals: Map<String, Any?> = mapOf(
        "units" to listOf("ა", "ბ", "გ", "დ", "ე", "ვ", "ზ", "ჱ", "თ"),
        "tens" to listOf("ი", "კ", "ლ", "მ", "ნ", "ჲ", "ო", "პ", "ჟ"),
        "hundreds" to listOf("რ", "ს", "ტ", "ჳ", "ფ", "ქ", "ღ", "ყ", "შ"),
        "thousands" to listOf("ჩ", "ც", "ძ", "წ", "ჭ", "ხ", "ჴ", "ჯ", "ჰ"),
        "tenThousand" to "ჵ",
        "range" to listOf(1, 10000)
    )

    /**
     * Words for cardinal and ordinal numbers. Below 100 Georgian counts in twenties: 21 = twenty-stem + და + 1 (ოცდაერთი). A round number takes a final ი (ოცი, ასი, ათასი); before a following number the stem is used (ას ერთი). Ordinals: only the last word changes; a round number is მე + stem + ე (მეოცე, მეასე); after a twenties stem with და, 1 is მეერთე (ოცდამეერთე), otherwise პირველი (ას პირველი); a multiple of a thousand above one is მე + the full multiplier + stem + ე (მეორიათასე).
     * რაოდენობითი და რიგობითი რიცხვების სიტყვები. 100-მდე ოცობითი თვლაა: 21 = ოცეულის ფუძე + და + 1 (ოცდაერთი). მრგვალ რიცხვს ბოლოში ი ემატება (ოცი, ასი, ათასი); მომდევნო რიცხვის წინ ფუძეა (ას ერთი). რიგობითი: იცვლება მხოლოდ ბოლო სიტყვა; მრგვალი რიცხვი: მე + ფუძე + ე (მეოცე, მეასე); ოცეულის შემდეგ (და-თი) 1 არის მეერთე (ოცდამეერთე), სხვაგან პირველი (ას პირველი); ათასის ჯერადი (ერთზე მეტი): მე + სრული მამრავლი + ფუძე + ე (მეორიათასე).
     * Source / წყარო: Lasha 2026-11-29
     */
    val cardinal: Map<String, Any?> = mapOf(
        "basic" to listOf("ნული", "ერთი", "ორი", "სამი", "ოთხი", "ხუთი", "ექვსი", "შვიდი", "რვა", "ცხრა", "ათი", "თერთმეტი", "თორმეტი", "ცამეტი", "თოთხმეტი", "თხუთმეტი", "თექვსმეტი", "ჩვიდმეტი", "თვრამეტი", "ცხრამეტი"),
        "twentiesStems" to listOf("ოც", "ორმოც", "სამოც", "ოთხმოც"),
        "hundredsStems" to listOf("ას", "ორას", "სამას", "ოთხას", "ხუთას", "ექვსას", "შვიდას", "რვაას", "ცხრაას"),
        "scales" to listOf(
            mapOf(
                "value" to 1000000000000L,
                "stem" to "ტრილიონ"
            ),
            mapOf(
                "value" to 1000000000,
                "stem" to "მილიარდ"
            ),
            mapOf(
                "value" to 1000000,
                "stem" to "მილიონ"
            ),
            mapOf(
                "value" to 1000,
                "stem" to "ათას"
            )
        ),
        "roundEnding" to "ი",
        "twentiesJoiner" to "და",
        "minus" to "მინუს",
        "maximum" to 999999999999999L,
        "ordinal" to mapOf(
            "one" to "პირველი",
            "prefix" to "მე",
            "suffix" to "ე"
        )
    )

    /**
     * Currency unit words. All have 100 minor units. The noun stays singular after a number (ხუთი ლარი). Parts are joined with და.
     * ვალუტის ერთეულების სახელები. ყველას აქვს 100 წვრილი ერთეული. რიცხვის შემდეგ სახელი მხოლობითშია (ხუთი ლარი). ნაწილები და-თი ერთდება.
     * Source / წყარო: Lasha 2026-11-29
     */
    val money: Map<String, Any?> = mapOf(
        "joiner" to "და",
        "currencies" to mapOf(
            "lari" to mapOf(
                "major" to "ლარი",
                "minor" to "თეთრი"
            ),
            "dollar" to mapOf(
                "major" to "დოლარი",
                "minor" to "ცენტი"
            ),
            "euro" to mapOf(
                "major" to "ევრო",
                "minor" to "ცენტი"
            )
        )
    )
}
