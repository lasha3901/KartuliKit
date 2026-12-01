// Generated from rules/data/typography/*.json by kotlin/build.gradle.kts (generateRules).
// Do not edit: change the JSON and run `./gradlew generateRules` in kotlin/.
// გენერირებულია kotlin/build.gradle.kts-ით (generateRules). არ შეცვალო: შეცვალე JSON და გაუშვი `./gradlew generateRules`.

package com.lashasoft.kartulikit.typography

internal object SharedRules {
    /**
     * Georgian quotes: „ opens and “ closes, nested quotes too. These pairs are replaced when their content has a Georgian letter; single quotes '…' are never touched.
     * ქართული ბრჭყალები: „ იხსნება, “ იხურება, ჩადგმულიც იგივე წყვილით. ეს წყვილები იცვლება, თუ შიგთავსში ქართული ასოა; ერთმაგი '…' არასდროს იცვლება.
     * Source / წყარო: Lasha 2026-11-29
     */
    val quotes: Map<String, Any?> = mapOf(
        "open" to "„",
        "close" to "“",
        "replaced" to listOf(
            mapOf(
                "name" to "straight",
                "open" to "\"",
                "close" to "\""
            ),
            mapOf(
                "name" to "curly",
                "open" to "“",
                "close" to "”"
            ),
            mapOf(
                "name" to "angle",
                "open" to "«",
                "close" to "»"
            )
        ),
        "untouched" to listOf("'")
    )
}
