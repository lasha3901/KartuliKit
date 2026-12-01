// Generated from rules/data/search/*.json by kotlin/build.gradle.kts (generateRules).
// Do not edit: change the JSON and run `./gradlew generateRules` in kotlin/.
// გენერირებულია kotlin/build.gradle.kts-ით (generateRules). არ შეცვალო: შეცვალე JSON და გაუშვი `./gradlew generateRules`.

package com.lashasoft.kartulikit.search

internal object SharedRules {
    /**
     * Search keys are lowercase Latin (National System without apostrophes), so aspirate/ejective pairs match each other (თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ). A Latin query is read left to right: a two-letter digraph (case-insensitive) first, then the single character exactly, then its lowercase; each gives alternative key fragments, from the Georgian keyboard layout (with Shift) and informal habits x=ხ, g=ღ, dj=ჯ, y=ყ, w=წ/ჭ. Georgian letters are romanized; apostrophes are skipped; anything else is lowercased. At most maxVariants keys per query word.
     * საძიებო გასაღებები lowercase ლათინურია (ეროვნული სისტემა აპოსტროფების გარეშე), ამიტომ მკვეთრი და ფშვინვიერი ერთმანეთს ემთხვევა (თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ). ლათინური მოთხოვნა მარცხნიდან იკითხება: ჯერ ორასოიანი (რეგისტრის გარეშე), მერე ზუსტად ერთი სიმბოლო, მერე მისი lowercase; თითოეული იძლევა გასაღების ვარიანტებს ქართული განლაგებიდან (Shift-ითაც) და ჩვევებიდან x=ხ, g=ღ, dj=ჯ, y=ყ, w=წ/ჭ. ქართული ასოები რომანიზდება; აპოსტროფები გამოიტოვება; დანარჩენი lowercase ხდება. მაქსიმუმ maxVariants გასაღები ერთ სიტყვაზე.
     * Source / წყარო: Lasha 2026-11-29
     */
    val queryLetters: Map<String, Any?> = mapOf(
        "digraphs" to mapOf(
            "ch" to listOf("ch"),
            "sh" to listOf("sh"),
            "kh" to listOf("kh"),
            "gh" to listOf("gh"),
            "ts" to listOf("ts"),
            "dz" to listOf("dz"),
            "zh" to listOf("zh"),
            "dj" to listOf("j")
        ),
        "singles" to mapOf(
            "a" to listOf("a"),
            "b" to listOf("b"),
            "c" to listOf("ts"),
            "d" to listOf("d"),
            "e" to listOf("e"),
            "f" to listOf("p"),
            "g" to listOf("g", "gh"),
            "h" to listOf("h"),
            "i" to listOf("i"),
            "j" to listOf("j"),
            "k" to listOf("k"),
            "l" to listOf("l"),
            "m" to listOf("m"),
            "n" to listOf("n"),
            "o" to listOf("o"),
            "p" to listOf("p"),
            "q" to listOf("q", "k"),
            "r" to listOf("r"),
            "s" to listOf("s"),
            "t" to listOf("t"),
            "u" to listOf("u"),
            "v" to listOf("v"),
            "w" to listOf("ts", "ch"),
            "x" to listOf("kh"),
            "y" to listOf("q"),
            "z" to listOf("z"),
            "R" to listOf("gh", "r"),
            "W" to listOf("ch", "ts"),
            "T" to listOf("t"),
            "S" to listOf("sh", "s"),
            "J" to listOf("zh", "j"),
            "Z" to listOf("dz", "z"),
            "C" to listOf("ch", "ts")
        ),
        "maxVariants" to 64
    )

    /**
     * Scores (0...1) for one query word against one text word; the best text word counts, and a multi-word query scores the average (every word must match). typo: base - step × typos. Typos forgiven by query word length (automatic): the first row whose minLength fits.
     * ქულები (0...1) მოთხოვნის ერთი სიტყვისთვის ტექსტის ერთ სიტყვასთან; ითვლება საუკეთესო, მრავალსიტყვიანი მოთხოვნისთვის საშუალო (ყველა სიტყვა უნდა დაემთხვეს). typo: base - step × შეცდომები. ნაპატიები შეცდომები მოთხოვნის სიტყვის სიგრძით (automatic): პირველი რიგი, რომლის minLength ერგება.
     * Source / წყარო: Lasha 2026-11-29, 2026-11-30 (S1)
     */
    val scoring: Map<String, Any?> = mapOf(
        "exact" to 1.0,
        "prefix" to 0.9,
        "wordForm" to 0.85,
        "typo" to mapOf(
            "base" to 0.8,
            "step" to 0.1
        ),
        "typoInPrefix" to mapOf(
            "base" to 0.7,
            "step" to 0.1
        ),
        "automaticTypos" to listOf(
            mapOf(
                "minLength" to 8,
                "typos" to 2
            ),
            mapOf(
                "minLength" to 4,
                "typos" to 1
            ),
            mapOf(
                "minLength" to 0,
                "typos" to 0
            )
        )
    )
}
