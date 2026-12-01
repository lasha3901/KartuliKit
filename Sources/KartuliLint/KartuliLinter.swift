// The linter: runs the rules on localized strings and files.
// lint: წესების გაშვება ლოკალიზებულ სტრიქონებსა და ფაილებზე.

import Foundation
import KartuliCore
import KartuliTypography

/// Checks Georgian translations with Georgian-specific rules.
///
/// ამოწმებს ქართულ თარგმანებს ქართული წესებით.
///
/// ```swift
/// let linter = KartuliLinter(configuration: LintConfiguration(usesBuiltinGlossary: true))
/// for diagnostic in try linter.lintFile(at: URL(fileURLWithPath: "Localizable.xcstrings")) {
///     print(diagnostic)  // Localizable.xcstrings:12: warning: [glossary] „დასეივება“ → „შენახვა“ (key: save)
/// }
/// ```
public struct KartuliLinter: Sendable {
    /// The rules, severities, allowed words and glossary. / წესები, დონეები, დაშვებული სიტყვები და გლოსარი.
    public var configuration: LintConfiguration

    /// Creates a linter. / ქმნის lint-ს.
    ///
    /// - Parameter configuration: The configuration. Default: every rule at its default severity, no glossary.
    ///   კონფიგურაცია. ნაგულისხმევად: ყველა წესი ნაგულისხმევი დონით, გლოსარის გარეშე.
    public init(configuration: LintConfiguration = LintConfiguration()) {
        self.configuration = configuration
    }

    /// One finding for a single string, before it has a file and line.
    /// ერთი სტრიქონის შედეგი, ფაილისა და ხაზის გარეშე.
    public struct Finding: Sendable, Hashable {
        /// The rule that found it. / წესი, რომელმაც იპოვა.
        public var rule: LintRule
        /// The severity from the configuration. / დონე კონფიგურაციიდან.
        public var severity: LintSeverity
        /// What is wrong and what to write instead. / რა არის არასწორი და რა უნდა ეწეროს.
        public var message: String
    }

    /// Checks one Georgian string. `value == nil` means the translation is missing.
    /// ამოწმებს ერთ ქართულ სტრიქონს. `value == nil` ნიშნავს, რომ თარგმანი აკლია.
    ///
    /// ```swift
    /// KartuliLinter().check("Cancel", source: "Cancel").map(\.rule)  // [.untranslated]
    /// ```
    ///
    /// - Parameters:
    ///   - value: The Georgian string, or `nil` if it is missing. / ქართული სტრიქონი, ან `nil`, თუ აკლია.
    ///   - source: The source (usually English) string, for placeholders and „untranslated“. / წყარო სტრიქონი.
    ///   - sourceIsKey: `true` when `source` is the key itself. / `true`, როცა `source` თვითონ გასაღებია.
    /// - Returns: The findings, without rules that are off. / შედეგები, გამორთული წესების გარეშე.
    public func check(_ value: String?, source: String? = nil, sourceIsKey: Bool = false) -> [Finding] {
        var findings: [Finding] = []
        func add(_ rule: LintRule, _ message: String) {
            let severity = configuration.severity(of: rule)
            if severity != .off { findings.append(Finding(rule: rule, severity: severity, message: message)) }
        }

        guard let value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            add(.untranslated, "missing Georgian translation")
            return findings
        }

        if let source {
            let sourcePlaceholders = Placeholder.all(in: source)
            // A key used as source without placeholders is probably an identifier, not text.
            // placeholder-ების გარეშე გასაღები, სავარაუდოდ, იდენტიფიკატორია და არა ტექსტი.
            if !(sourceIsKey && sourcePlaceholders.isEmpty) {
                let georgian = Placeholder.all(in: value)
                if !Self.samePlaceholders(sourcePlaceholders, georgian) {
                    let list = { (items: [Placeholder]) in items.isEmpty ? "none" : items.map(\.text).joined(separator: " ") }
                    add(.placeholders, "placeholders differ: source \(list(sourcePlaceholders)), Georgian \(list(georgian))")
                }
            }
        }

        // Text without placeholders and allowed words, for letter checks.
        // ტექსტი placeholder-ებისა და დაშვებული სიტყვების გარეშე, ასოების შესამოწმებლად.
        var letters = Placeholder.removing(from: value)
        for word in configuration.allow where !word.isEmpty {
            while let range = letters.range(of: word, options: .caseInsensitive) {
                letters.replaceSubrange(range, with: " ")
            }
        }

        if letters.contains(where: \.isLetter) && !letters.containsGeorgian {
            add(.untranslated, "no Georgian letters: „\(value)“")
        }

        for word in letters.kartuliMixedScriptWords {
            let foreign = word.filter { $0.isLetter && !String($0).containsGeorgian }
            add(.mixedScript, "„\(word)“ mixes Georgian with other letters: \(String(foreign))")
        }

        let issues = value.kartuliTypographyIssues
        if issues.contains(where: { $0.kind == .nonGeorgianQuotes }) {
            add(.quotes, "non-Georgian quotes around Georgian text, write: \(value.kartuliTypographyFixed())")
        }
        for issue in issues where issue.kind == .unbalancedQuote {
            add(.quotes, "quote \(issue.found) without its pair")
        }

        if value.contains("\u{2014}") {
            add(.emDash, "em dash — in Georgian text, write a short hyphen -")
        }

        for match in configuration.effectiveGlossary.matches(in: value) {
            var message = "„\(match.found)“ → „\(match.entry.use)“"
            if let note = match.entry.note { message += " (\(note))" }
            add(.glossary, message)
        }
        return findings
    }

    /// Checks entries read from `file`. / ამოწმებს `file`-იდან წაკითხულ ჩანაწერებს.
    ///
    /// - Parameters:
    ///   - entries: The entries. / ჩანაწერები.
    ///   - file: The path shown in the diagnostics. / გზა, რომელიც შედეგებში ჩანს.
    /// - Returns: One diagnostic per finding. / თითო შედეგზე ერთი diagnostic.
    public func lint(_ entries: [LocalizedEntry], file: String) -> [LintDiagnostic] {
        entries.flatMap { entry in
            check(entry.value, source: entry.source, sourceIsKey: entry.sourceIsKey).map {
                LintDiagnostic(file: file, line: entry.line, severity: $0.severity, rule: $0.rule,
                               message: $0.message, key: entry.displayKey)
            }
        }
    }

    /// Reads and checks a `.xcstrings` or `.strings` file. For `ka.lproj/X.strings` the source is
    /// `en.lproj/X.strings` or `Base.lproj/X.strings` next to it, when present.
    ///
    /// კითხულობს და ამოწმებს `.xcstrings` ან `.strings` ფაილს. `ka.lproj/X.strings`-ის წყაროა გვერდით
    /// არსებული `en.lproj/X.strings` ან `Base.lproj/X.strings`.
    ///
    /// - Parameters:
    ///   - url: The file. / ფაილი.
    ///   - displayPath: The path shown in the diagnostics. Default `url.path`. / გზა, რომელიც შედეგებში ჩანს.
    /// - Returns: The diagnostics. / შედეგები.
    /// - Throws: ``LintInputError`` for a file that cannot be read or parsed. / ``LintInputError``, თუ ფაილი ვერ იკითხება.
    public func lintFile(at url: URL, displayPath: String? = nil) throws -> [LintDiagnostic] {
        let path = displayPath ?? url.path
        switch url.pathExtension.lowercased() {
        case "xcstrings":
            let entries = try StringCatalogReader.entries(from: Data(contentsOf: url), language: configuration.language)
            return lint(entries, file: path)
        case "strings":
            return lint(try stringsEntries(at: url), file: path)
        default:
            throw LintInputError("\(path): unsupported file type (use .xcstrings or .strings)")
        }
    }

    private func stringsEntries(at url: URL) throws -> [LocalizedEntry] {
        let pairs = try StringsFileReader.pairs(in: StringsFileReader.text(of: Data(contentsOf: url)))
        let folder = url.deletingLastPathComponent()
        let root = folder.deletingLastPathComponent()
        var source: [String: String]?
        if folder.lastPathComponent == "\(configuration.language).lproj" {
            for name in ["en", "Base"] {
                let candidate = root.appendingPathComponent("\(name).lproj").appendingPathComponent(url.lastPathComponent)
                if FileManager.default.fileExists(atPath: candidate.path) {
                    let sourcePairs = try StringsFileReader.pairs(in: StringsFileReader.text(of: Data(contentsOf: candidate)))
                    source = Dictionary(sourcePairs.map { ($0.key, $0.value) }, uniquingKeysWith: { a, _ in a })
                    var entries = pairs.map {
                        LocalizedEntry(key: $0.key, source: source?[$0.key], value: $0.value, line: $0.line)
                    }
                    let translated = Set(pairs.map(\.key))
                    for pair in sourcePairs where !translated.contains(pair.key) {
                        entries.append(LocalizedEntry(key: pair.key, source: pair.value, value: nil, line: 1))
                    }
                    return entries
                }
            }
        }
        return pairs.map { LocalizedEntry(key: $0.key, source: nil, value: $0.value, line: $0.line) }
    }

    /// The files to check under `url`: every `.xcstrings`, and `.strings` inside `<language>.lproj`.
    /// შესამოწმებელი ფაილები `url`-ში: ყველა `.xcstrings` და `.strings` `<language>.lproj`-ში.
    ///
    /// - Parameter url: A folder, or one file. / საქაღალდე ან ერთი ფაილი.
    /// - Returns: The files. / ფაილები.
    public func localizationFiles(in url: URL) -> [URL] {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            return [url]
        }
        guard let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: nil) else { return [] }
        var files: [URL] = []
        for case let file as URL in enumerator {
            let name = file.lastPathComponent
            if name == ".build" || name == ".git" || name == "DerivedData" {
                enumerator.skipDescendants()
                continue
            }
            switch file.pathExtension.lowercased() {
            case "xcstrings":
                files.append(file)
            case "strings" where file.deletingLastPathComponent().lastPathComponent == "\(configuration.language).lproj":
                files.append(file)
            default:
                break
            }
        }
        return files.sorted { $0.path < $1.path }
    }

    static func samePlaceholders(_ source: [Placeholder], _ georgian: [Placeholder]) -> Bool {
        func positional(_ items: [Placeholder]) -> [Int: String] {
            Dictionary(items.compactMap { item in item.position.map { ($0, item.type) } }, uniquingKeysWith: { a, _ in a })
        }
        func named(_ items: [Placeholder]) -> [String] {
            items.filter { $0.position == nil }.map(\.type).sorted()
        }
        return positional(source) == positional(georgian) && named(source) == named(georgian)
    }
}
