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
        .executable(name: "kartuli-lint", targets: ["kartuli-lint"]),
        .plugin(name: "KartuliLintPlugin", targets: ["KartuliLintPlugin"]),
        .plugin(name: "KartuliLintCommand", targets: ["KartuliLintCommand"]),
    ],
    targets: [
        // Script detection, mixed-script search, normalization.
        // დამწერლობის ამოცნობა, შერეული დამწერლობა, ნორმალიზაცია.
        .target(name: "KartuliCore"),

        // Uppercasing without unwanted Mtavruli, SwiftUI helpers.
        // uppercase მთავრულის კონტროლით, SwiftUI დამხმარეები.
        .target(name: "KartuliCasing", dependencies: ["KartuliCore"]),

        // Official romanization (2002), keyboard layout fixes, informal translit.
        // ოფიციალური რომანიზაცია (2002), კლავიატურის განლაგება, არაფორმალური translit.
        .target(name: "KartuliTranslit", dependencies: ["KartuliCore"]),

        // Numbers in words (vigesimal), ordinals, money, alphabetic numerals.
        // რიცხვები სიტყვებით (ოცობითი), რიგობითი, ფული, ანბანური რიცხვები.
        .target(name: "KartuliNumbers", dependencies: ["KartuliCore"]),

        // Search normalization (tbilisi = თბილისი), prefix and typo-tolerant matching.
        // ძებნის ნორმალიზაცია (tbilisi = თბილისი), prefix და შეცდომების მიმტევებელი ძებნა.
        .target(name: "KartuliSearch", dependencies: ["KartuliCore", "KartuliTranslit", "KartuliGrammar"]),
        // Georgian quotes, word count, issues for kartuli-lint.
        // ქართული ბრჭყალები, სიტყვების თვლა, შეცდომები kartuli-lint-ისთვის.
        .target(name: "KartuliTypography", dependencies: ["KartuliCore"]),

        // Month and weekday forms, „2026 წლის 30 ნოემბერი“, relative time, durations.
        // თვეებისა და კვირის დღეების ფორმები, თარიღი, ფარდობითი დრო, ხანგრძლივობა.
        .target(name: "KartuliDates", dependencies: ["KartuliNumbers"]),

        // Prices „1 234.50 ₾“ and phone numbers „+995 555 12 34 56“.
        // ფასები „1 234.50 ₾“ და ტელეფონის ნომრები „+995 555 12 34 56“.
        .target(name: "KartuliFormat", dependencies: ["KartuliNumbers"]),

        // Noun cases and postpositions, number + noun, Latin words with endings.
        // ბრუნვები და თანდებულები, რიცხვი + სახელი, ლათინური სიტყვები დაბოლოებით.
        .target(name: "KartuliGrammar", dependencies: ["KartuliNumbers"]),

        // Checks Georgian translations (.xcstrings, .strings): glossary, quotes, placeholders.
        // ქართული თარგმანების შემოწმება (.xcstrings, .strings): გლოსარი, ბრჭყალები, placeholder-ები.
        .target(name: "KartuliLint", dependencies: ["KartuliCore", "KartuliTypography"]),
        .executableTarget(name: "kartuli-lint", dependencies: ["KartuliLint"]),

        // Shows kartuli-lint warnings in Xcode and SwiftPM builds; `swift package kartuli-lint` runs it by hand.
        // kartuli-lint-ის გაფრთხილებები Xcode-სა და SwiftPM-ის build-ში; `swift package kartuli-lint` - ხელით.
        .plugin(name: "KartuliLintPlugin", capability: .buildTool(), dependencies: ["kartuli-lint"]),
        .plugin(
            name: "KartuliLintCommand",
            capability: .command(
                intent: .custom(verb: "kartuli-lint", description: "Check Georgian translations / ქართული თარგმანების შემოწმება")
            ),
            dependencies: ["kartuli-lint"]
        ),

        // Loads the shared JSON test cases and tables from `rules/` (tests only, Foundation allowed).
        // საერთო JSON ტესტებისა და ცხრილების ჩატვირთვა `rules/`-დან (მხოლოდ ტესტებისთვის, Foundation დასაშვებია).
        .target(name: "KartuliTestSupport", path: "Tests/KartuliTestSupport"),

        .testTarget(name: "KartuliCoreTests", dependencies: ["KartuliCore", "KartuliTestSupport"]),
        .testTarget(name: "KartuliCasingTests", dependencies: ["KartuliCasing", "KartuliTestSupport"]),
        .testTarget(name: "KartuliTranslitTests", dependencies: ["KartuliTranslit", "KartuliCore", "KartuliTestSupport"]),
        .testTarget(name: "KartuliNumbersTests", dependencies: ["KartuliNumbers", "KartuliTestSupport"]),
        .testTarget(name: "KartuliSearchTests", dependencies: ["KartuliSearch", "KartuliTestSupport"]),
        .testTarget(name: "KartuliTypographyTests", dependencies: ["KartuliTypography", "KartuliTestSupport"]),
        .testTarget(name: "KartuliDatesTests", dependencies: ["KartuliDates", "KartuliNumbers", "KartuliTestSupport"]),
        .testTarget(name: "KartuliFormatTests", dependencies: ["KartuliFormat", "KartuliTestSupport"]),
        .testTarget(name: "KartuliGrammarTests", dependencies: ["KartuliGrammar", "KartuliNumbers", "KartuliTestSupport"]),
        .testTarget(name: "KartuliLintTests", dependencies: ["KartuliLint"]),
    ],
    swiftLanguageModes: [.v6]
)
