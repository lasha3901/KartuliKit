import Foundation
import Testing
@testable import KartuliLint

// Rules confirmed by Lasha (2026-11-30): L1-L8. / ლაშას მიერ დადასტურებული წესები.

@Suite("Placeholders / placeholder-ები")
struct PlaceholderTests {
    @Test func formats() {
        #expect(Placeholder.all(in: "%@ წაიშალა").map(\.type) == ["@"])
        #expect(Placeholder.all(in: "%1$@: %2$lld ფაილი, 50%%").map(\.type) == ["@", "lld"])
        #expect(Placeholder.all(in: "%1$@: %2$lld ფაილი").map(\.position) == [1, 2])
        #expect(Placeholder.all(in: "%.2f ₾").map(\.type) == ["f"])
        #expect(Placeholder.all(in: "%i").map(\.type) == ["d"])
        #expect(Placeholder.all(in: "%#@files@ წაიშალა").map(\.type) == ["#@files@"])
        #expect(Placeholder.all(in: "გამარჯობა, {name}!").map(\.type) == ["{name}"])
        #expect(Placeholder.all(in: "100% უფასო").isEmpty)
        #expect(Placeholder.all(in: "{ არა placeholder }").isEmpty)
    }

    @Test func comparison() {
        let same = { (a: String, b: String) in
            KartuliLinter.samePlaceholders(Placeholder.all(in: a), Placeholder.all(in: b))
        }
        #expect(same("%d files deleted", "%d ფაილი წაიშალა"))
        #expect(!same("%d files deleted", "%@ ფაილი წაიშალა"))
        #expect(!same("%d files deleted", "ფაილები წაიშალა"))
        // Positional arguments may change order. / პოზიციური არგუმენტების რიგი შეიძლება შეიცვალოს.
        #expect(same("%1$@ sent %2$d photos", "%2$d ფოტო გამოაგზავნა %1$@-მ"))
        #expect(!same("%1$@ sent %2$d photos", "%2$@ ფოტო გამოაგზავნა %1$d-მ"))
        #expect(same("Hello, {name}", "გამარჯობა, {name}"))
        #expect(!same("Hello, {name}", "გამარჯობა, {user}"))
    }
}

@Suite("Glossary / გლოსარი")
struct GlossaryTests {
    let accident = Glossary([GlossaryEntry(avoid: "ავარი*", use: "საგზაო შემთხვევა")])

    @Test func stemMatchesCaseForms() {
        // L2: `ავარი*` finds every case form. / L2: `ავარი*` ყველა ბრუნვის ფორმას პოულობს.
        for text in ["ავარია მოხდა", "ავარიის შემდეგ", "ავარიაში მოყვა", "ავარიით"] {
            #expect(accident.matches(in: text).map(\.entry.use) == ["საგზაო შემთხვევა"], "\(text)")
        }
        #expect(accident.matches(in: "საგზაო შემთხვევა").isEmpty)
        #expect(accident.matches(in: "ᲐᲕᲐᲠᲘᲐ").map(\.found) == ["ᲐᲕᲐᲠᲘᲐ"])
    }

    @Test func exactWordWithoutStar() {
        let glossary = Glossary([GlossaryEntry(avoid: "სეივი", use: "შენახვა")])
        #expect(glossary.matches(in: "სეივი").count == 1)
        #expect(glossary.matches(in: "სეივის").isEmpty)
    }

    @Test func multiWordPattern() {
        let glossary = Glossary([GlossaryEntry(avoid: "app store", use: "App Store")])
        #expect(glossary.matches(in: "გადმოწერე app store-იდან").isEmpty)
        #expect(glossary.matches(in: "იპოვე app store ში").map(\.found) == ["app store"])
    }

    @Test func builtin() {
        // L8: the approved starting list. / L8: დადასტურებული საწყისი სია.
        let cases = [
            ("ფაილის დასეივება ვერ მოხერხდა", "შენახვა"),
            ("დადილითება", "წაშლა"),
            ("გამოწერის დაქენსელება", "გაუქმება"),
            ("ფოტოს დაშეარება", "გაზიარება"),
            ("დალოგინება საჭიროა", "შესვლა"),
            ("დაუნლოადი დასრულდა", "ჩამოტვირთვა"),
            ("აფლოადი", "ატვირთვა"),
            ("ახალი აფდეითი", "განახლება"),
            ("სეთინგებში გადადი", "პარამეტრები"),
        ]
        for (text, use) in cases {
            #expect(Glossary.builtin.matches(in: text).map(\.entry.use) == [use], "\(text)")
        }
        #expect(Glossary.builtin.matches(in: "ფაილის შენახვა ვერ მოხერხდა").isEmpty)
        // ავარია is not built-in: too general. / ავარია ჩაშენებულში არ არის: ძალიან ზოგადია.
        #expect(Glossary.builtin.matches(in: "სერვერის ავარია").isEmpty)
    }

    @Test func yaml() throws {
        let glossary = try Glossary(yaml: """
            # LashaSoft glossary
            - avoid: "ავარი*"
              use: "საგზაო შემთხვევა"
              note: DMV
            - avoid: [დასეივებ*, სეივ*]
              use: შენახვა
            - avoid:
                - ლოგინ*
                - დალოგინებ*
              use: შესვლა
            """)
        #expect(glossary.entries == [
            GlossaryEntry(avoid: "ავარი*", use: "საგზაო შემთხვევა", note: "DMV"),
            GlossaryEntry(avoid: ["დასეივებ*", "სეივ*"], use: "შენახვა"),
            GlossaryEntry(avoid: ["ლოგინ*", "დალოგინებ*"], use: "შესვლა"),
        ])
        let nested = try Glossary(yaml: "glossary:\n  - avoid: ავარი*\n    use: საგზაო შემთხვევა\n")
        #expect(nested.entries == [GlossaryEntry(avoid: "ავარი*", use: "საგზაო შემთხვევა")])
    }

    @Test func json() throws {
        let glossary = try Glossary(json: Data("""
            [{"avoid": "ავარი*", "use": "საგზაო შემთხვევა"}, {"avoid": ["სეივ*"], "use": "შენახვა", "note": "UI"}]
            """.utf8))
        #expect(glossary.entries == [
            GlossaryEntry(avoid: "ავარი*", use: "საგზაო შემთხვევა"),
            GlossaryEntry(avoid: "სეივ*", use: "შენახვა", note: "UI"),
        ])
        #expect(throws: LintInputError.self) { try Glossary(json: Data(#"[{"avoid": "x"}]"#.utf8)) }
    }
}

@Suite("Rules / წესები")
struct RuleTests {
    let linter = KartuliLinter(configuration: LintConfiguration(allow: ["iPhone", "Wi-Fi", "LashaSoft"]))

    func rules(_ value: String?, source: String? = nil) -> [LintRule] {
        linter.check(value, source: source).map(\.rule)
    }

    @Test func untranslated() {
        // L4 examples. / L4-ის მაგალითები.
        #expect(rules("შენახვა", source: "Save") == [])
        #expect(rules(nil, source: "Delete") == [.untranslated])
        #expect(rules("  ", source: "Delete") == [.untranslated])
        #expect(rules("Cancel", source: "Cancel") == [.untranslated])
        #expect(rules("iPhone", source: "iPhone") == [])
        #expect(rules("%d / %d", source: "%d / %d") == [])
        #expect(rules("Wi-Fi LashaSoft", source: "Wi-Fi LashaSoft") == [])
        #expect(rules("%lld", source: "%lld") == [])
    }

    @Test func placeholdersAreErrors() {
        // L6: only placeholders are errors. / L6: error მხოლოდ placeholder-ებია.
        let findings = linter.check("%@ ფაილი წაიშალა", source: "%d files deleted")
        #expect(findings.map(\.rule) == [.placeholders])
        #expect(findings.first?.severity == .error)
        #expect(findings.first?.message == "placeholders differ: source %d, Georgian %@")
        #expect(rules("ფაილები წაიშალა", source: "%d files deleted") == [.placeholders])
    }

    @Test func keyAsSourceWithoutPlaceholders() {
        // An identifier key (`price_format`) is not compared. / იდენტიფიკატორი გასაღები არ შედარდება.
        #expect(linter.check("%@ ლარი", source: "price_format", sourceIsKey: true).isEmpty)
        #expect(linter.check("ლარი", source: "%@ GEL", sourceIsKey: true).map(\.rule) == [.placeholders])
    }

    @Test func mixedScript() {
        let findings = linter.check("თბილისი და ქუთaისი")
        #expect(findings.map(\.rule) == [.mixedScript])
        #expect(findings.first?.message == "„ქუთaისი“ mixes Georgian with other letters: a")
        // A placeholder glued to a word is not mixed script. / სიტყვაზე მიწებებული placeholder შერევა არ არის.
        #expect(rules("%dფაილი") == [])
        #expect(rules("iPhone-ზე") == [])
    }

    @Test func quotes() {
        let findings = linter.check("ფილმი \"ჯარისკაცის მამა\"")
        #expect(findings.map(\.rule) == [.quotes])
        #expect(findings.first?.message == "non-Georgian quotes around Georgian text, write: ფილმი „ჯარისკაცის მამა“")
        #expect(rules("ფილმი „ჯარისკაცის მამა“") == [])
        #expect(rules("ღილაკი \"OK\"") == [])
    }

    @Test func emDashIsOffByDefault() {
        // L3: off by default, opt-in. / L3: ნაგულისხმევად გამორთულია.
        #expect(rules("შენახვა — დასრულდა") == [])
        let strict = KartuliLinter(configuration: LintConfiguration(severities: [.emDash: .warning]))
        #expect(strict.check("შენახვა — დასრულდა").map(\.rule) == [.emDash])
        #expect(strict.check("შენახვა - დასრულდა").isEmpty)
    }

    @Test func glossaryIsWarningOnly() {
        let config = LintConfiguration(glossary: Glossary([GlossaryEntry(avoid: "ავარი*", use: "საგზაო შემთხვევა")]))
        let findings = KartuliLinter(configuration: config).check("ავარიის შემდეგ")
        #expect(findings.map(\.rule) == [.glossary])
        #expect(findings.first?.severity == .warning)
        #expect(findings.first?.message == "„ავარიის“ → „საგზაო შემთხვევა“")
        // Built-in glossary only when enabled. / ჩაშენებული გლოსარი მხოლოდ ჩართვისას.
        #expect(rules("დასეივება") == [])
        let builtin = KartuliLinter(configuration: LintConfiguration(usesBuiltinGlossary: true))
        #expect(builtin.check("დასეივება").map(\.rule) == [.glossary])
    }
}

@Suite("Configuration / კონფიგურაცია")
struct ConfigurationTests {
    @Test func reads() throws {
        let config = try LintConfiguration(json: Data("""
            {
              "language": "ka",
              "rules": { "glossary": "error", "em-dash": "warning", "quotes": "off" },
              "allow": ["iPhone"],
              "builtinGlossary": true,
              "glossary": [ { "avoid": "ავარი*", "use": "საგზაო შემთხვევა" } ]
            }
            """.utf8))
        #expect(config.severity(of: .glossary) == .error)
        #expect(config.severity(of: .emDash) == .warning)
        #expect(config.severity(of: .quotes) == .off)
        #expect(config.severity(of: .placeholders) == .error)
        #expect(config.allow == ["iPhone"])
        #expect(config.usesBuiltinGlossary)
        #expect(config.effectiveGlossary.entries.count == 1 + Glossary.builtin.entries.count)
    }

    @Test func rejectsMistakes() {
        #expect(throws: LintInputError.self) { try LintConfiguration(json: Data(#"{"rules": {"glosary": "error"}}"#.utf8)) }
        #expect(throws: LintInputError.self) { try LintConfiguration(json: Data(#"{"rules": {"glossary": "fatal"}}"#.utf8)) }
        #expect(throws: LintInputError.self) { try LintConfiguration(json: Data(#"{"alow": []}"#.utf8)) }
    }

    @Test func glossaryFiles() throws {
        let folder = try TemporaryFolder()
        try folder.write("kartuli-glossary.yaml", "- avoid: ავარი*\n  use: საგზაო შემთხვევა\n")
        try folder.write(".kartuli-lint.json", #"{"glossaryFiles": ["kartuli-glossary.yaml"]}"#)
        let config = try LintConfiguration(contentsOf: folder.url.appendingPathComponent(".kartuli-lint.json"))
        #expect(config.glossary.entries == [GlossaryEntry(avoid: "ავარი*", use: "საგზაო შემთხვევა")])
    }
}

@Suite("Files / ფაილები")
struct FileTests {
    static let catalog = """
        {
          "sourceLanguage" : "en",
          "strings" : {
            "Cancel" : {
              "localizations" : {
                "ka" : { "stringUnit" : { "state" : "translated", "value" : "Cancel" } }
              }
            },
            "files_deleted" : {
              "localizations" : {
                "en" : {
                  "variations" : { "plural" : {
                    "one" : { "stringUnit" : { "state" : "translated", "value" : "%lld file deleted" } },
                    "other" : { "stringUnit" : { "state" : "translated", "value" : "%lld files deleted" } }
                  } }
                },
                "ka" : {
                  "variations" : { "plural" : {
                    "other" : { "stringUnit" : { "state" : "translated", "value" : "%@ ფაილი წაიშალა" } }
                  } }
                }
              }
            },
            "iPhone" : { "shouldTranslate" : false },
            "Save" : {
              "localizations" : {
                "ka" : { "stringUnit" : { "state" : "translated", "value" : "შენახვა" } }
              }
            },
            "Delete" : { }
          },
          "version" : "1.0"
        }
        """

    @Test func stringCatalog() throws {
        let entries = try StringCatalogReader.entries(from: Data(Self.catalog.utf8))
        #expect(entries.map(\.displayKey) == ["Cancel", "files_deleted/plural.other", "Save", "Delete"])
        #expect(entries.map(\.line) == [4, 9, 25, 30])
        #expect(entries[1].source == "%lld files deleted")
        #expect(entries[3].value == nil)

        let diagnostics = KartuliLinter().lint(entries, file: "Localizable.xcstrings")
        #expect(diagnostics.map(\.description) == [
            "Localizable.xcstrings:4: warning: [untranslated] no Georgian letters: „Cancel“ (key: Cancel)",
            "Localizable.xcstrings:9: error: [placeholders] placeholders differ: source %lld, Georgian %@ (key: files_deleted/plural.other)",
            "Localizable.xcstrings:30: warning: [untranslated] missing Georgian translation (key: Delete)",
        ])
    }

    @Test func stringsFile() throws {
        let pairs = try StringsFileReader.pairs(in: """
            /* Settings screen */
            "settings.title" = "პარამეტრები";
            // A comment
            "greeting" = "გამარჯობა, \\"%@\\"!\\n";
            unquoted_key = "მნიშვნელობა";
            """)
        #expect(pairs.map(\.key) == ["settings.title", "greeting", "unquoted_key"])
        #expect(pairs.map(\.line) == [2, 4, 5])
        #expect(pairs[1].value == "გამარჯობა, \"%@\"!\n")
        #expect(throws: LintInputError.self) { try StringsFileReader.pairs(in: #""a" = "b""#) }
    }

    @Test func stringsWithSourceFolder() throws {
        let folder = try TemporaryFolder()
        try folder.write("en.lproj/Localizable.strings", """
            "save" = "Save";
            "count" = "%d files";
            "delete" = "Delete";
            """)
        try folder.write("ka.lproj/Localizable.strings", """
            "save" = "დასეივება";
            "count" = "%@ ფაილი";
            """, encoding: .utf16)
        let linter = KartuliLinter(configuration: LintConfiguration(usesBuiltinGlossary: true))
        let files = linter.localizationFiles(in: folder.url)
        #expect(files.map(\.lastPathComponent) == ["Localizable.strings"])
        let diagnostics = try linter.lintFile(at: files[0], displayPath: "ka.lproj/Localizable.strings")
        #expect(diagnostics.map(\.description) == [
            "ka.lproj/Localizable.strings:1: warning: [glossary] „დასეივება“ → „შენახვა“ (key: save)",
            "ka.lproj/Localizable.strings:2: error: [placeholders] placeholders differ: source %d, Georgian %@ (key: count)",
            "ka.lproj/Localizable.strings:1: warning: [untranslated] missing Georgian translation (key: delete)",
        ])
    }
}

/// A temporary folder removed at the end of the test. / დროებითი საქაღალდე.
final class TemporaryFolder {
    let url: URL

    init() throws {
        url = FileManager.default.temporaryDirectory.appendingPathComponent("kartuli-lint-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    }

    func write(_ path: String, _ text: String, encoding: String.Encoding = .utf8) throws {
        let file = url.appendingPathComponent(path)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try text.write(to: file, atomically: true, encoding: encoding)
    }

    deinit { try? FileManager.default.removeItem(at: url) }
}
