// Configuration: `.kartuli-lint.json`.
// კონფიგურაცია: `.kartuli-lint.json`.

import Foundation

/// What `kartuli-lint` checks and how strictly.
///
/// რას ამოწმებს `kartuli-lint` და რამდენად მკაცრად.
///
/// ```json
/// {
///   "language": "ka",
///   "rules": { "glossary": "error", "em-dash": "warning" },
///   "allow": ["iPhone", "Wi-Fi", "LashaSoft"],
///   "builtinGlossary": true,
///   "glossaryFiles": ["kartuli-glossary.yaml"],
///   "glossary": [ { "avoid": "ავარი*", "use": "საგზაო შემთხვევა" } ]
/// }
/// ```
public struct LintConfiguration: Sendable, Hashable {
    /// The language code of the Georgian localization. / ქართული ლოკალიზაციის ენის კოდი.
    public var language: String
    /// Severity per rule; a missing rule uses ``LintRule/defaultSeverity``.
    /// დონე თითოეული წესისთვის; თუ არ არის, ``LintRule/defaultSeverity``.
    public var severities: [LintRule: LintSeverity]
    /// Words and phrases that are not translated (brands): skipped by `untranslated` and `mixed-script`.
    /// სიტყვები და ფრაზები, რომლებიც არ ითარგმნება (ბრენდები): `untranslated` და `mixed-script` მათ გამოტოვებს.
    public var allow: [String]
    /// The project's glossary. / პროექტის გლოსარი.
    public var glossary: Glossary
    /// Also use ``Glossary/builtin``. / ``Glossary/builtin``-იც გამოიყენოს.
    public var usesBuiltinGlossary: Bool

    /// Creates a configuration. The defaults check Georgian with every rule at its default severity.
    /// ქმნის კონფიგურაციას. ნაგულისხმევად ქართული მოწმდება ყველა წესით, ნაგულისხმევი დონით.
    ///
    /// - Parameters:
    ///   - language: See ``language``. Default `"ka"`. / იხ. ``language``.
    ///   - severities: See ``severities``. / იხ. ``severities``.
    ///   - allow: See ``allow``. / იხ. ``allow``.
    ///   - glossary: See ``glossary``. / იხ. ``glossary``.
    ///   - usesBuiltinGlossary: See ``usesBuiltinGlossary``. Default `false`. / იხ. ``usesBuiltinGlossary``.
    public init(
        language: String = "ka",
        severities: [LintRule: LintSeverity] = [:],
        allow: [String] = [],
        glossary: Glossary = Glossary(),
        usesBuiltinGlossary: Bool = false
    ) {
        self.language = language
        self.severities = severities
        self.allow = allow
        self.glossary = glossary
        self.usesBuiltinGlossary = usesBuiltinGlossary
    }

    /// The severity used for `rule`. / `rule`-ის დონე.
    ///
    /// - Parameter rule: A rule. / წესი.
    /// - Returns: The configured severity, or the rule's default. / მითითებული დონე, ან წესის ნაგულისხმევი.
    public func severity(of rule: LintRule) -> LintSeverity {
        severities[rule] ?? rule.defaultSeverity
    }

    /// The project glossary, plus the built-in one when enabled.
    /// პროექტის გლოსარი და, თუ ჩართულია, ჩაშენებულიც.
    public var effectiveGlossary: Glossary {
        usesBuiltinGlossary ? Glossary(glossary.entries + Glossary.builtin.entries) : glossary
    }

    /// Reads `.kartuli-lint.json`. `glossaryFiles` are relative to the configuration file.
    /// კითხულობს `.kartuli-lint.json`-ს. `glossaryFiles` კონფიგურაციის ფაილის მიმართ ფარდობითია.
    ///
    /// - Parameter url: The configuration file. / კონფიგურაციის ფაილი.
    /// - Throws: ``LintInputError`` for a file that cannot be read or parsed. / ``LintInputError``, თუ ფაილი ვერ იკითხება.
    public init(contentsOf url: URL) throws {
        try self.init(json: try Data(contentsOf: url), baseDirectory: url.deletingLastPathComponent())
    }

    /// Reads the configuration from JSON. / კითხულობს კონფიგურაციას JSON-იდან.
    ///
    /// - Parameters:
    ///   - data: The JSON. / JSON.
    ///   - baseDirectory: The folder that `glossaryFiles` are relative to. / საქაღალდე, რომლის მიმართაც `glossaryFiles` ფარდობითია.
    /// - Throws: ``LintInputError`` for invalid JSON or a missing glossary file. / ``LintInputError`` არასწორი JSON-ისთვის ან გლოსარის ფაილის არარსებობისას.
    public init(json data: Data, baseDirectory: URL? = nil) throws {
        let object: Any
        do {
            object = try JSONSerialization.jsonObject(with: data)
        } catch {
            throw LintInputError("configuration: invalid JSON (\(error.localizedDescription))")
        }
        guard let fields = object as? [String: Any] else {
            throw LintInputError("configuration: expected a JSON object")
        }
        let known: Set = ["language", "rules", "allow", "builtinGlossary", "glossaryFiles", "glossary"]
        if let unknown = fields.keys.filter({ !known.contains($0) }).sorted().first {
            throw LintInputError("configuration: unknown key `\(unknown)`")
        }
        self.init()
        if let language = fields["language"] {
            guard let language = language as? String else { throw LintInputError("configuration: `language` must be a string") }
            self.language = language
        }
        if let rules = fields["rules"] {
            guard let rules = rules as? [String: Any] else { throw LintInputError("configuration: `rules` must be an object") }
            for (name, value) in rules {
                guard let rule = LintRule(rawValue: name) else {
                    let names = LintRule.allCases.map(\.rawValue).joined(separator: ", ")
                    throw LintInputError("configuration: unknown rule `\(name)` (rules: \(names))")
                }
                guard let text = value as? String, let severity = LintSeverity(rawValue: text) else {
                    throw LintInputError("configuration: rule `\(name)` must be \"off\", \"warning\" or \"error\"")
                }
                severities[rule] = severity
            }
        }
        if let allow = fields["allow"] {
            guard let allow = allow as? [String] else { throw LintInputError("configuration: `allow` must be a list of strings") }
            self.allow = allow
        }
        if let builtin = fields["builtinGlossary"] {
            guard let builtin = builtin as? Bool else { throw LintInputError("configuration: `builtinGlossary` must be true or false") }
            usesBuiltinGlossary = builtin
        }
        var entries: [GlossaryEntry] = []
        if let inline = fields["glossary"] {
            entries += try Glossary(jsonList: inline).entries
        }
        if let files = fields["glossaryFiles"] {
            guard let files = files as? [String] else { throw LintInputError("configuration: `glossaryFiles` must be a list of paths") }
            for path in files {
                let url = path.hasPrefix("/") || baseDirectory == nil
                    ? URL(fileURLWithPath: path)
                    : baseDirectory!.appendingPathComponent(path)
                guard FileManager.default.fileExists(atPath: url.path) else {
                    throw LintInputError("configuration: glossary file not found: \(url.path)")
                }
                entries += try Glossary(contentsOf: url).entries
            }
        }
        glossary = Glossary(entries)
    }
}
