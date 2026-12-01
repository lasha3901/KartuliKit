// Generated from rules/data/grammar/*.json by kotlin/build.gradle.kts (generateRules).
// Do not edit: change the JSON and run `./gradlew generateRules` in kotlin/.
// გენერირებულია kotlin/build.gradle.kts-ით (generateRules). არ შეცვალო: შეცვალე JSON და გაუშვი `./gradlew generateRules`.

package com.lashasoft.kartulikit.grammar

internal object SharedRules {
    /**
     * An adjective (or number word) before a noun. Only words ending in ი change; words ending in another vowel never change. No syncope. The plural does not change the adjective. Each adjective of a phrase agrees. base: word or stem (without the final ი).
     * ზედსართავი (ან რიცხვითი სახელი) არსებითის წინ. იცვლება მხოლოდ ი-ზე დაბოლოებული; სხვა ხმოვანზე დაბოლოებული არასდროს. კვეცა არ ხდება. მრავლობითი ზედსართავს არ ცვლის. ფრაზის ყოველი ზედსართავი ეთანხმება. base: word ან stem (ბოლო ი-ს გარეშე).
     * Source / წყარო: Lasha 2026-11-30 (A1-A3)
     */
    val adjectives: Map<String, Any?> = mapOf(
        "changingFinalLetter" to "ი",
        "forms" to mapOf(
            "nominative" to mapOf(
                "base" to "word",
                "ending" to ""
            ),
            "ergative" to mapOf(
                "base" to "stem",
                "ending" to "მა"
            ),
            "dative" to mapOf(
                "base" to "stem",
                "ending" to ""
            ),
            "genitive" to mapOf(
                "base" to "word",
                "ending" to ""
            ),
            "instrumental" to mapOf(
                "base" to "word",
                "ending" to ""
            ),
            "adverbial" to mapOf(
                "base" to "stem",
                "ending" to ""
            ),
            "inside" to mapOf(
                "base" to "stem",
                "ending" to ""
            ),
            "on" to mapOf(
                "base" to "stem",
                "ending" to ""
            ),
            "at" to mapOf(
                "base" to "stem",
                "ending" to ""
            ),
            "from" to mapOf(
                "base" to "word",
                "ending" to ""
            ),
            "until" to mapOf(
                "base" to "stem",
                "ending" to ""
            ),
            "for" to mapOf(
                "base" to "word",
                "ending" to ""
            )
        )
    )

    /**
     * Finding possible noun stems of a word form, for search. Remove one ending (longest list first, every match is a candidate), then the plural marker, then optionally one dropped final vowel; map a syncopated stem back to the full stem (from nouns.json knownStems: the nominative without its final ი). Keep stems of at least minimumStemLength letters.
     * სიტყვის ფორმის შესაძლო ფუძეები, ძებნისთვის. მოიშორე ერთი დაბოლოება (ყოველი დამთხვევა კანდიდატია), მერე მრავლობითის ნიშანი, მერე, სურვილისამებრ, ერთი ბოლო ხმოვანი; შეკვეცილი ფუძე სრულზე დააბრუნე (nouns.json knownStems: სახელობითი ბოლო ი-ს გარეშე). დატოვე მინიმუმ minimumStemLength ასოიანი ფუძეები.
     * Source / წყარო: Lasha 2026-11-30 (G8, S1-S4)
     */
    val nounStems: Map<String, Any?> = mapOf(
        "formEndings" to listOf("ისთვის", "სთვის", "იდან", "ამდე", "სთან", "თან", "დან", "მდე", "ში", "ზე", "ის", "ით", "თი", "ად", "მა", "დ", "მ", "ს", "ი"),
        "pluralMarker" to "ებ",
        "droppedFinalVowels" to listOf("ა", "ე", "ი"),
        "minimumStemLength" to 3
    )

    /**
     * Noun forms (cases without the vocative, and postpositions). A noun's class is chosen by its last letter; a word ending in anything else (Latin, digits) is attached with a hyphen. Each form is base + ending, where base is: word (the whole nominative), stem (the word without its final vowel), vowelStem (the syncopated stem if known, otherwise stem). Stems that lose a vowel are never guessed: only knownStems or a stem given by the app.
     * სახელის ფორმები (ბრუნვები წოდებითის გარეშე და თანდებულები). კლასი ბოლო ასოთი ირჩევა; სხვა ბოლოსიანი სიტყვა (ლათინური, ციფრები) დეფისით მიებმება. ყოველი ფორმა არის base + ending, სადაც base: word (მთელი სახელობითი), stem (სიტყვა ბოლო ხმოვნის გარეშე), vowelStem (შეკვეცილი ფუძე, თუ ცნობილია, სხვაგან stem). კვეცა არასდროს გამოიცნობა: მხოლოდ knownStems ან აპის მიცემული ფუძე.
     * Source / წყარო: Lasha 2026-11-30 (G1-G7, PR #13 review)
     */
    val nouns: Map<String, Any?> = mapOf(
        "forms" to listOf("nominative", "ergative", "dative", "genitive", "instrumental", "adverbial", "inside", "on", "at", "from", "until", "for"),
        "classes" to listOf(
            mapOf(
                "id" to "i",
                "finalLetters" to listOf("ი"),
                "plural" to mapOf(
                    "base" to "vowelStem",
                    "ending" to "ები"
                ),
                "forms" to mapOf(
                    "nominative" to mapOf(
                        "base" to "word",
                        "ending" to ""
                    ),
                    "ergative" to mapOf(
                        "base" to "stem",
                        "ending" to "მა"
                    ),
                    "dative" to mapOf(
                        "base" to "stem",
                        "ending" to "ს"
                    ),
                    "genitive" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ის"
                    ),
                    "instrumental" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ით"
                    ),
                    "adverbial" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ად"
                    ),
                    "inside" to mapOf(
                        "base" to "stem",
                        "ending" to "ში"
                    ),
                    "on" to mapOf(
                        "base" to "stem",
                        "ending" to "ზე"
                    ),
                    "at" to mapOf(
                        "base" to "stem",
                        "ending" to "თან"
                    ),
                    "from" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "იდან"
                    ),
                    "until" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ამდე"
                    ),
                    "for" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ისთვის"
                    )
                )
            ),
            mapOf(
                "id" to "a",
                "finalLetters" to listOf("ა"),
                "plural" to mapOf(
                    "base" to "vowelStem",
                    "ending" to "ები"
                ),
                "forms" to mapOf(
                    "nominative" to mapOf(
                        "base" to "word",
                        "ending" to ""
                    ),
                    "ergative" to mapOf(
                        "base" to "word",
                        "ending" to "მ"
                    ),
                    "dative" to mapOf(
                        "base" to "word",
                        "ending" to "ს"
                    ),
                    "genitive" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ის"
                    ),
                    "instrumental" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ით"
                    ),
                    "adverbial" to mapOf(
                        "base" to "word",
                        "ending" to "დ"
                    ),
                    "inside" to mapOf(
                        "base" to "word",
                        "ending" to "ში"
                    ),
                    "on" to mapOf(
                        "base" to "word",
                        "ending" to "ზე"
                    ),
                    "at" to mapOf(
                        "base" to "word",
                        "ending" to "სთან"
                    ),
                    "from" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "იდან"
                    ),
                    "until" to mapOf(
                        "base" to "word",
                        "ending" to "მდე"
                    ),
                    "for" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ისთვის"
                    )
                )
            ),
            mapOf(
                "id" to "e",
                "finalLetters" to listOf("ე"),
                "plural" to mapOf(
                    "base" to "word",
                    "ending" to "ები"
                ),
                "forms" to mapOf(
                    "nominative" to mapOf(
                        "base" to "word",
                        "ending" to ""
                    ),
                    "ergative" to mapOf(
                        "base" to "word",
                        "ending" to "მ"
                    ),
                    "dative" to mapOf(
                        "base" to "word",
                        "ending" to "ს"
                    ),
                    "genitive" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ის"
                    ),
                    "instrumental" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ით"
                    ),
                    "adverbial" to mapOf(
                        "base" to "word",
                        "ending" to "დ"
                    ),
                    "inside" to mapOf(
                        "base" to "word",
                        "ending" to "ში"
                    ),
                    "on" to mapOf(
                        "base" to "word",
                        "ending" to "ზე"
                    ),
                    "at" to mapOf(
                        "base" to "word",
                        "ending" to "სთან"
                    ),
                    "from" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "იდან"
                    ),
                    "until" to mapOf(
                        "base" to "word",
                        "ending" to "მდე"
                    ),
                    "for" to mapOf(
                        "base" to "vowelStem",
                        "ending" to "ისთვის"
                    )
                )
            ),
            mapOf(
                "id" to "ou",
                "finalLetters" to listOf("ო", "უ"),
                "plural" to mapOf(
                    "base" to "word",
                    "ending" to "ები"
                ),
                "forms" to mapOf(
                    "nominative" to mapOf(
                        "base" to "word",
                        "ending" to ""
                    ),
                    "ergative" to mapOf(
                        "base" to "word",
                        "ending" to "მ"
                    ),
                    "dative" to mapOf(
                        "base" to "word",
                        "ending" to "ს"
                    ),
                    "genitive" to mapOf(
                        "base" to "word",
                        "ending" to "ს"
                    ),
                    "instrumental" to mapOf(
                        "base" to "word",
                        "ending" to "თი"
                    ),
                    "adverbial" to mapOf(
                        "base" to "word",
                        "ending" to "დ"
                    ),
                    "inside" to mapOf(
                        "base" to "word",
                        "ending" to "ში"
                    ),
                    "on" to mapOf(
                        "base" to "word",
                        "ending" to "ზე"
                    ),
                    "at" to mapOf(
                        "base" to "word",
                        "ending" to "სთან"
                    ),
                    "from" to mapOf(
                        "base" to "word",
                        "ending" to "დან"
                    ),
                    "until" to mapOf(
                        "base" to "word",
                        "ending" to "მდე"
                    ),
                    "for" to mapOf(
                        "base" to "word",
                        "ending" to "სთვის"
                    )
                )
            )
        ),
        "attached" to mapOf(
            "separator" to "-",
            "plural" to "ები",
            "endings" to mapOf(
                "nominative" to "",
                "ergative" to "მა",
                "dative" to "ს",
                "genitive" to "ის",
                "instrumental" to "ით",
                "adverbial" to "ად",
                "inside" to "ში",
                "on" to "ზე",
                "at" to "თან",
                "from" to "იდან",
                "until" to "ამდე",
                "for" to "ისთვის"
            )
        ),
        "knownStems" to mapOf(
            "იანვარი" to "იანვრ",
            "თებერვალი" to "თებერვლ",
            "სექტემბერი" to "სექტემბრ",
            "ოქტომბერი" to "ოქტომბრ",
            "ნოემბერი" to "ნოემბრ",
            "დეკემბერი" to "დეკემბრ"
        )
    )
}
