// swift-tools-version: 6.0
// KartuliKit - Georgian language support for Swift.
// KartuliKit - ქართული ენის მხარდაჭერა Swift-ისთვის.
//
// Each module is a separate target and library product, so apps import only what they need.
// თითოეული მოდული ცალკე target-ია და ცალკე library, რომ აპმა მხოლოდ საჭირო შემოიტანოს.

import PackageDescription

let package = Package(
    name: "KartuliKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
    ],
    products: [
        .library(name: "KartuliCore", targets: ["KartuliCore"]),
        .library(name: "KartuliCasing", targets: ["KartuliCasing"]),
        .library(name: "KartuliTranslit", targets: ["KartuliTranslit"]),
        .library(name: "KartuliNumbers", targets: ["KartuliNumbers"]),
        .library(name: "KartuliSearch", targets: ["KartuliSearch"]),
        .library(name: "KartuliTypography", targets: ["KartuliTypography"]),
        .library(name: "KartuliDates", targets: ["KartuliDates"]),
        .library(name: "KartuliFormat", targets: ["KartuliFormat"]),
        .library(name: "KartuliGrammar", targets: ["KartuliGrammar"]),
        .library(name: "KartuliLint", targets: ["KartuliLint"]),
        .library(name: "KartuliDictionary", targets: ["KartuliDictionary"]),
        .executable(name: "kartuli-lint", targets: ["kartuli-lint"]),
        .plugin(name: "KartuliLintPlugin", targets: ["KartuliLintPlugin"]),
        .plugin(name: "KartuliLintCommand", targets: ["KartuliLintCommand"]),
    ],
    targets: [
        // Script detection, mixed-script search, normalization.
        // დამწერლობის ამოცნობა, შერეული დამწერლობა, ნორმალიზაცია.
        .target(name: "KartuliCore", path: "swift/Sources/KartuliCore"),

        // Uppercasing without unwanted Mtavruli, SwiftUI helpers.
        // uppercase მთავრულის კონტროლით, SwiftUI დამხმარეები.
        .target(name: "KartuliCasing", dependencies: ["KartuliCore"], path: "swift/Sources/KartuliCasing"),

        // Official romanization (2002), keyboard layout fixes, informal translit.
        // ოფიციალური რომანიზაცია (2002), კლავიატურის განლაგება, არაფორმალური translit.
        .target(name: "KartuliTranslit", dependencies: ["KartuliCore"], path: "swift/Sources/KartuliTranslit"),

        // Numbers in words (vigesimal), ordinals, money, alphabetic numerals.
        // რიცხვები სიტყვებით (ოცობითი), რიგობითი, ფული, ანბანური რიცხვები.
        .target(name: "KartuliNumbers", dependencies: ["KartuliCore"], path: "swift/Sources/KartuliNumbers"),

        // Search normalization (tbilisi = თბილისი), prefix and typo-tolerant matching.
        // ძებნის ნორმალიზაცია (tbilisi = თბილისი), prefix და შეცდომების მიმტევებელი ძებნა.
        .target(name: "KartuliSearch", dependencies: ["KartuliCore", "KartuliTranslit", "KartuliGrammar"], path: "swift/Sources/KartuliSearch"),
        // Georgian quotes, word count, issues for kartuli-lint.
        // ქართული ბრჭყალები, სიტყვების თვლა, შეცდომები kartuli-lint-ისთვის.
        .target(name: "KartuliTypography", dependencies: ["KartuliCore"], path: "swift/Sources/KartuliTypography"),

        // Month and weekday forms, „2026 წლის 30 ნოემბერი“, relative time, durations.
        // თვეებისა და კვირის დღეების ფორმები, თარიღი, ფარდობითი დრო, ხანგრძლივობა.
        .target(name: "KartuliDates", dependencies: ["KartuliNumbers"], path: "swift/Sources/KartuliDates"),

        // Prices „1 234.50 ₾“ and phone numbers „+995 555 12 34 56“.
        // ფასები „1 234.50 ₾“ და ტელეფონის ნომრები „+995 555 12 34 56“.
        .target(name: "KartuliFormat", dependencies: ["KartuliNumbers"], path: "swift/Sources/KartuliFormat"),

        // Noun cases and postpositions, number + noun, Latin words with endings.
        // ბრუნვები და თანდებულები, რიცხვი + სახელი, ლათინური სიტყვები დაბოლოებით.
        .target(name: "KartuliGrammar", dependencies: ["KartuliNumbers"], path: "swift/Sources/KartuliGrammar"),

        // Optional word list (~200k forms, ~6 MB resource): informal Latin → Georgian (kudi → ქუდი).
        // არასავალდებულო სიტყვების სია (~200 ათასი ფორმა, ~6 MB): ჩატის ლათინური → ქართული (kudi → ქუდი).
        .target(
            name: "KartuliDictionary", path: "swift/Sources/KartuliDictionary",
            resources: [.copy("Resources/words.tsv")]
        ),

        // Checks Georgian translations (.xcstrings, .strings): glossary, quotes, placeholders.
        // ქართული თარგმანების შემოწმება (.xcstrings, .strings): გლოსარი, ბრჭყალები, placeholder-ები.
        .target(name: "KartuliLint", dependencies: ["KartuliCore", "KartuliTypography"], path: "swift/Sources/KartuliLint"),
        .executableTarget(name: "kartuli-lint", dependencies: ["KartuliLint"], path: "swift/Sources/kartuli-lint"),

        // Shows kartuli-lint warnings in Xcode and SwiftPM builds; `swift package kartuli-lint` runs it by hand.
        // kartuli-lint-ის გაფრთხილებები Xcode-სა და SwiftPM-ის build-ში; `swift package kartuli-lint` - ხელით.
        .plugin(
            name: "KartuliLintPlugin", capability: .buildTool(), dependencies: ["kartuli-lint"],
            path: "swift/Plugins/KartuliLintPlugin"
        ),
        .plugin(
            name: "KartuliLintCommand",
            capability: .command(
                intent: .custom(verb: "kartuli-lint", description: "Check Georgian translations / ქართული თარგმანების შემოწმება")
            ),
            dependencies: ["kartuli-lint"],
            path: "swift/Plugins/KartuliLintCommand"
        ),

        // Loads the shared JSON test cases and tables from `rules/` (tests only, Foundation allowed).
        // საერთო JSON ტესტებისა და ცხრილების ჩატვირთვა `rules/`-დან (მხოლოდ ტესტებისთვის, Foundation დასაშვებია).
        .target(name: "KartuliTestSupport", path: "swift/Tests/KartuliTestSupport"),

        .testTarget(name: "KartuliCoreTests", dependencies: ["KartuliCore", "KartuliTestSupport"], path: "swift/Tests/KartuliCoreTests"),
        .testTarget(name: "KartuliCasingTests", dependencies: ["KartuliCasing", "KartuliTestSupport"], path: "swift/Tests/KartuliCasingTests"),
        .testTarget(name: "KartuliTranslitTests", dependencies: ["KartuliTranslit", "KartuliCore", "KartuliTestSupport"], path: "swift/Tests/KartuliTranslitTests"),
        .testTarget(name: "KartuliNumbersTests", dependencies: ["KartuliNumbers", "KartuliTestSupport"], path: "swift/Tests/KartuliNumbersTests"),
        .testTarget(name: "KartuliSearchTests", dependencies: ["KartuliSearch", "KartuliTestSupport"], path: "swift/Tests/KartuliSearchTests"),
        .testTarget(name: "KartuliTypographyTests", dependencies: ["KartuliTypography", "KartuliTestSupport"], path: "swift/Tests/KartuliTypographyTests"),
        .testTarget(name: "KartuliDatesTests", dependencies: ["KartuliDates", "KartuliNumbers", "KartuliTestSupport"], path: "swift/Tests/KartuliDatesTests"),
        .testTarget(name: "KartuliFormatTests", dependencies: ["KartuliFormat", "KartuliTestSupport"], path: "swift/Tests/KartuliFormatTests"),
        .testTarget(name: "KartuliGrammarTests", dependencies: ["KartuliGrammar", "KartuliNumbers", "KartuliTestSupport"], path: "swift/Tests/KartuliGrammarTests"),
        .testTarget(name: "KartuliDictionaryTests", dependencies: ["KartuliDictionary", "KartuliTestSupport"], path: "swift/Tests/KartuliDictionaryTests"),
        .testTarget(name: "KartuliLintTests", dependencies: ["KartuliLint"], path: "swift/Tests/KartuliLintTests"),
    ],
    swiftLanguageModes: [.v6]
)
