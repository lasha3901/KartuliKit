// Generated from rules/data/dictionary/*.json by kotlin/build.gradle.kts (generateRules).
// Do not edit: change the JSON and run `./gradlew generateRules` in kotlin/.
// გენერირებულია kotlin/build.gradle.kts-ით (generateRules). არ შეცვალო: შეცვალე JSON და გაუშვი `./gradlew generateRules`.

package com.lashasoft.kartulikit.dictionary

internal object SharedRules {
    /**
     * Word forms added by hand to words.tsv (approved by Lasha), with the count they get when the sources don't have them. Build: node rules/tools/build-dictionary.mjs.
     * ხელით დამატებული ფორმები words.tsv-ში (ლაშას თანხმობით), რაოდენობით, რომელსაც იღებენ, თუ წყაროებში არ არის. აწყობა: node rules/tools/build-dictionary.mjs.
     * Source / წყარო: Lasha 2026-12-01
     */
    val extraWords: Map<String, Any?> = mapOf(
        "words" to mapOf(
            "ოკ" to 0
        )
    )

    /**
     * Informal (chat) Latin → Georgian letters. Same letters as search (query-letters.json, D1) plus tch=ჭ. Multi-letter units match case-insensitively; a single character is looked up exactly, then in lowercase. The first letter of each list is used for words that are not in the word list (D2: t→თ, k→ქ, p→პ, ch→ჩ, ts→ც, tch→ჭ, f→ფ); other first letters follow the Georgian keyboard layout.
     * ჩატის ლათინური → ქართული ასოები. იგივე ასოები, რაც ძებნაში (query-letters.json, D1), პლუს tch=ჭ. რამდენიმეასოიანი ერთეულები რეგისტრის გარეშე ემთხვევა; ერთი სიმბოლო ჯერ ზუსტად, მერე lowercase-ით. თითოეული სიის პირველი ასო გამოიყენება სიტყვებისთვის, რომლებიც სიაში არ არის (D2: t→თ, k→ქ, p→პ, ch→ჩ, ts→ც, tch→ჭ, f→ფ); დანარჩენი პირველი ასოები ქართული განლაგებიდანაა.
     * Source / წყარო: Lasha 2026-11-29 (search letters), 2026-12-01 (D1, D2)
     */
    val informalLetters: Map<String, Any?> = mapOf(
        "units" to mapOf(
            "tch" to listOf("ჭ"),
            "ch" to listOf("ჩ", "ჭ"),
            "sh" to listOf("შ"),
            "kh" to listOf("ხ"),
            "gh" to listOf("ღ"),
            "ts" to listOf("ც", "წ"),
            "dz" to listOf("ძ"),
            "zh" to listOf("ჟ"),
            "dj" to listOf("ჯ")
        ),
        "singles" to mapOf(
            "a" to listOf("ა"),
            "b" to listOf("ბ"),
            "c" to listOf("ც", "წ"),
            "d" to listOf("დ"),
            "e" to listOf("ე"),
            "f" to listOf("ფ", "პ"),
            "g" to listOf("გ", "ღ"),
            "h" to listOf("ჰ"),
            "i" to listOf("ი"),
            "j" to listOf("ჯ"),
            "k" to listOf("ქ", "კ"),
            "l" to listOf("ლ"),
            "m" to listOf("მ"),
            "n" to listOf("ნ"),
            "o" to listOf("ო"),
            "p" to listOf("პ", "ფ"),
            "q" to listOf("ყ", "ქ", "კ"),
            "r" to listOf("რ"),
            "s" to listOf("ს"),
            "t" to listOf("თ", "ტ"),
            "u" to listOf("უ"),
            "v" to listOf("ვ"),
            "w" to listOf("წ", "ც", "ჭ", "ჩ"),
            "x" to listOf("ხ"),
            "y" to listOf("ყ"),
            "z" to listOf("ზ"),
            "C" to listOf("ჩ", "ჭ", "ც", "წ"),
            "J" to listOf("ჟ", "ჯ"),
            "R" to listOf("ღ", "რ"),
            "S" to listOf("შ", "ს"),
            "T" to listOf("თ", "ტ"),
            "W" to listOf("ჭ", "ჩ", "წ", "ც"),
            "Z" to listOf("ძ", "ზ")
        )
    )
}
