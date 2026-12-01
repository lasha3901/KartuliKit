// Generated from rules/data/translit/*.json by kotlin/build.gradle.kts (generateRules).
// Do not edit: change the JSON and run `./gradlew generateRules` in kotlin/.
// გენერირებულია kotlin/build.gradle.kts-ით (generateRules). არ შეცვალო: შეცვალე JSON და გაუშვი `./gradlew generateRules`.

package com.lashasoft.kartulikit.translit

internal object SharedRules {
    /**
     * Standard Georgian phonetic layout on US QWERTY, the same on macOS and iOS. Shift + a key without its own entry in 'shifted' types the unshifted letter.
     * სტანდარტული ქართული ფონეტიკური განლაგება US QWERTY-ზე, ერთნაირი macOS-ზე და iOS-ზე. Shift + კლავიში, რომელიც 'shifted'-ში არ არის, Shift-ის გარეშე ასოს კრეფს.
     * Source / წყარო: Lasha 2026-11-29
     */
    val keyboardGeorgianQwerty: Map<String, Any?> = mapOf(
        "unshifted" to mapOf(
            "a" to "ა",
            "b" to "ბ",
            "c" to "ც",
            "d" to "დ",
            "e" to "ე",
            "f" to "ფ",
            "g" to "გ",
            "h" to "ჰ",
            "i" to "ი",
            "j" to "ჯ",
            "k" to "კ",
            "l" to "ლ",
            "m" to "მ",
            "n" to "ნ",
            "o" to "ო",
            "p" to "პ",
            "q" to "ქ",
            "r" to "რ",
            "s" to "ს",
            "t" to "ტ",
            "u" to "უ",
            "v" to "ვ",
            "w" to "წ",
            "x" to "ხ",
            "y" to "ყ",
            "z" to "ზ"
        ),
        "shifted" to mapOf(
            "W" to "ჭ",
            "R" to "ღ",
            "T" to "თ",
            "S" to "შ",
            "J" to "ჟ",
            "Z" to "ძ",
            "C" to "ჩ"
        )
    )

    /**
     * National System of romanization (2002). Ejective letters get a mark only when the ejectiveMark option asks for it.
     * ეროვნული რომანიზაციის სისტემა (2002). მკვეთრებს ნიშანი მხოლოდ ejectiveMark პარამეტრით ემატება.
     * Source / წყარო: National System 2002; confirmed by Lasha 2026-11-29
     */
    val romanization: Map<String, Any?> = mapOf(
        "ejectiveMarks" to mapOf(
            "none" to "",
            "apostrophe" to "'",
            "typographicApostrophe" to "’"
        ),
        "defaultEjectiveMark" to "none",
        "letters" to listOf(
            mapOf(
                "georgian" to "ა",
                "latin" to "a"
            ),
            mapOf(
                "georgian" to "ბ",
                "latin" to "b"
            ),
            mapOf(
                "georgian" to "გ",
                "latin" to "g"
            ),
            mapOf(
                "georgian" to "დ",
                "latin" to "d"
            ),
            mapOf(
                "georgian" to "ე",
                "latin" to "e"
            ),
            mapOf(
                "georgian" to "ვ",
                "latin" to "v"
            ),
            mapOf(
                "georgian" to "ზ",
                "latin" to "z"
            ),
            mapOf(
                "georgian" to "თ",
                "latin" to "t"
            ),
            mapOf(
                "georgian" to "ი",
                "latin" to "i"
            ),
            mapOf(
                "georgian" to "კ",
                "latin" to "k",
                "ejective" to true
            ),
            mapOf(
                "georgian" to "ლ",
                "latin" to "l"
            ),
            mapOf(
                "georgian" to "მ",
                "latin" to "m"
            ),
            mapOf(
                "georgian" to "ნ",
                "latin" to "n"
            ),
            mapOf(
                "georgian" to "ო",
                "latin" to "o"
            ),
            mapOf(
                "georgian" to "პ",
                "latin" to "p",
                "ejective" to true
            ),
            mapOf(
                "georgian" to "ჟ",
                "latin" to "zh"
            ),
            mapOf(
                "georgian" to "რ",
                "latin" to "r"
            ),
            mapOf(
                "georgian" to "ს",
                "latin" to "s"
            ),
            mapOf(
                "georgian" to "ტ",
                "latin" to "t",
                "ejective" to true
            ),
            mapOf(
                "georgian" to "უ",
                "latin" to "u"
            ),
            mapOf(
                "georgian" to "ფ",
                "latin" to "p"
            ),
            mapOf(
                "georgian" to "ქ",
                "latin" to "k"
            ),
            mapOf(
                "georgian" to "ღ",
                "latin" to "gh"
            ),
            mapOf(
                "georgian" to "ყ",
                "latin" to "q",
                "ejective" to true
            ),
            mapOf(
                "georgian" to "შ",
                "latin" to "sh"
            ),
            mapOf(
                "georgian" to "ჩ",
                "latin" to "ch"
            ),
            mapOf(
                "georgian" to "ც",
                "latin" to "ts"
            ),
            mapOf(
                "georgian" to "ძ",
                "latin" to "dz"
            ),
            mapOf(
                "georgian" to "წ",
                "latin" to "ts",
                "ejective" to true
            ),
            mapOf(
                "georgian" to "ჭ",
                "latin" to "ch",
                "ejective" to true
            ),
            mapOf(
                "georgian" to "ხ",
                "latin" to "kh"
            ),
            mapOf(
                "georgian" to "ჯ",
                "latin" to "j"
            ),
            mapOf(
                "georgian" to "ჰ",
                "latin" to "h"
            )
        ),
        "archaic" to listOf(
            mapOf(
                "georgian" to "ჱ",
                "latin" to "ey",
                "name" to "he",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჲ",
                "latin" to "y",
                "name" to "hie",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჳ",
                "latin" to "w",
                "name" to "vie",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჴ",
                "latin" to "q",
                "name" to "har",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჵ",
                "latin" to "o",
                "name" to "hoe",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჶ",
                "latin" to "f",
                "name" to "fi",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჷ",
                "latin" to "e",
                "name" to "yn",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჸ",
                "latin" to "",
                "name" to "elifi",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჹ",
                "latin" to "g",
                "name" to "turned gan",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჺ",
                "latin" to "",
                "name" to "ain",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჽ",
                "latin" to "",
                "name" to "aen",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჾ",
                "latin" to "",
                "name" to "hard sign",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჿ",
                "latin" to "",
                "name" to "labial sign",
                "provisional" to true
            ),
            mapOf(
                "georgian" to "ჼ",
                "latin" to "n",
                "name" to "modifier letter nar",
                "provisional" to true
            )
        ),
        "otherScripts" to mapOf(
            "mtavruli" to "romanize the Mkhedruli equivalent, then uppercase the Latin",
            "asomtavruli" to "romanize the Mkhedruli equivalent",
            "nuskhuri" to "romanize the Mkhedruli equivalent"
        )
    )
}
