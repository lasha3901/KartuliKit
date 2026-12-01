// One finding of the linter, printed in Xcode's format.
// lint-ის ერთი შედეგი, Xcode-ის ფორმატში დაბეჭდილი.

/// One problem found in a localization file.
///
/// ლოკალიზაციის ფაილში ნაპოვნი ერთი პრობლემა.
public struct LintDiagnostic: Sendable, Hashable, CustomStringConvertible {
    /// The file path as given. / ფაილის გზა.
    public var file: String
    /// The 1-based line number. / ხაზის ნომერი (1-დან).
    public var line: Int
    /// The severity. / დონე.
    public var severity: LintSeverity
    /// The rule that found it. / წესი, რომელმაც იპოვა.
    public var rule: LintRule
    /// What is wrong and what to write instead. / რა არის არასწორი და რა უნდა ეწეროს.
    public var message: String
    /// The localization key, with the variation path if any (`files_count/plural.one`).
    /// ლოკალიზაციის გასაღები, ვარიაციის გზით, თუ არის (`files_count/plural.one`).
    public var key: String?

    /// Creates a diagnostic. / ქმნის diagnostic-ს.
    ///
    /// - Parameters:
    ///   - file: See ``file``. / იხ. ``file``.
    ///   - line: See ``line``. / იხ. ``line``.
    ///   - severity: See ``severity``. / იხ. ``severity``.
    ///   - rule: See ``rule``. / იხ. ``rule``.
    ///   - message: See ``message``. / იხ. ``message``.
    ///   - key: See ``key``. / იხ. ``key``.
    public init(file: String, line: Int, severity: LintSeverity, rule: LintRule, message: String, key: String?) {
        self.file = file
        self.line = line
        self.severity = severity
        self.rule = rule
        self.message = message
        self.key = key
    }

    /// Xcode's format: `file:line: warning: [rule] message (key: k)`.
    /// Xcode-ის ფორმატი: `file:line: warning: [rule] message (key: k)`.
    public var description: String {
        var text = "\(file):\(line): \(severity.rawValue): [\(rule.rawValue)] \(message)"
        if let key { text += " (key: \(key))" }
        return text
    }
}
