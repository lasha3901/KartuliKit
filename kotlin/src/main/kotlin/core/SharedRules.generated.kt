// Generated from rules/data/core/*.json by kotlin/build.gradle.kts (generateRules).
// Do not edit: change the JSON and run `./gradlew generateRules` in kotlin/.
// გენერირებულია kotlin/build.gradle.kts-ით (generateRules). არ შეცვალო: შეცვალე JSON და გაუშვი `./gradlew generateRules`.

package com.lashasoft.kartulikit.core

internal object SharedRules {
    /**
     * Unicode ranges of the scripts KartuliKit tells apart (inclusive, hex). Mtavruli is the uppercase of Mkhedruli (Unicode 11); Asomtavruli and Nuskhuri (Khutsuri) are an uppercase/lowercase pair. U+10FB (paragraph separator) and U+10FC (modifier letter nar) have no script here. Latin and Cyrillic count only alphabetic characters in their ranges. invisibles: removed by normalization.
     * იმ დამწერლობების Unicode დიაპაზონები, რომლებსაც KartuliKit არჩევს (ჩათვლით, hex). მთავრული მხედრულის uppercase-ია (Unicode 11); ასომთავრული და ნუსხური (ხუცური) uppercase/lowercase წყვილია. U+10FB (აბზაცის გამყოფი) და U+10FC (ნარის ნიშანი) აქ დამწერლობა არ აქვს. ლათინური და კირილიცა მხოლოდ ასოებს ითვლის თავის დიაპაზონში. invisibles: ნორმალიზაცია შლის.
     * Source / წყარო: Unicode 15
     */
    val scripts: Map<String, Any?> = mapOf(
        "scripts" to mapOf(
            "mkhedruli" to listOf(
                listOf("10D0", "10FA"),
                listOf("10FD", "10FF")
            ),
            "mtavruli" to listOf(
                listOf("1C90", "1CBA"),
                listOf("1CBD", "1CBF")
            ),
            "asomtavruli" to listOf(
                listOf("10A0", "10C5"),
                listOf("10C7", "10C7"),
                listOf("10CD", "10CD")
            ),
            "nuskhuri" to listOf(
                listOf("2D00", "2D25"),
                listOf("2D27", "2D27"),
                listOf("2D2D", "2D2D")
            ),
            "latin" to listOf(
                listOf("0041", "005A"),
                listOf("0061", "007A"),
                listOf("00C0", "00D6"),
                listOf("00D8", "00F6"),
                listOf("00F8", "024F"),
                listOf("1E00", "1EFF"),
                listOf("FF21", "FF3A"),
                listOf("FF41", "FF5A")
            ),
            "cyrillic" to listOf(
                listOf("0400", "052F"),
                listOf("1C80", "1C88"),
                listOf("2DE0", "2DFF"),
                listOf("A640", "A69F")
            )
        ),
        "invisibles" to listOf("200B", "200C", "200D", "2060", "FEFF", "00AD")
    )
}
