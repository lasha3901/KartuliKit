// Lint rules and their severity.
// lint-ის წესები და მათი დონე.

/// How serious a rule's finding is.
///
/// რამდენად სერიოზულია წესის მიერ ნაპოვნი პრობლემა.
public enum LintSeverity: String, Sendable, Hashable, CaseIterable, Comparable {
    /// The rule does not run. / წესი არ მუშაობს.
    case off
    /// Shown, but does not stop the build. / ჩანს, მაგრამ build-ს არ აჩერებს.
    case warning
    /// Stops the build or CI (exit code 1). / build-ს ან CI-ს აჩერებს (გასვლის კოდი 1).
    case error

    /// `off` < `warning` < `error`. / `off` < `warning` < `error` (გამორთული < გაფრთხილება < შეცდომა).
    public static func < (lhs: LintSeverity, rhs: LintSeverity) -> Bool {
        let order: [LintSeverity] = [.off, .warning, .error]
        return order.firstIndex(of: lhs)! < order.firstIndex(of: rhs)!
    }
}

/// A rule that `kartuli-lint` checks. Only Georgian-specific rules: KartuliKit is not a grammar or spelling tool.
///
/// წესი, რომელსაც `kartuli-lint` ამოწმებს. მხოლოდ ქართულთან დაკავშირებული წესები: KartuliKit გრამატიკის ან
/// ორთოგრაფიის ხელსაწყო არ არის.
public enum LintRule: String, Sendable, Hashable, CaseIterable {
    /// A term to avoid, from the glossary: „დასეივება“ → „შენახვა“.
    /// გლოსარის მიხედვით ასარიდებელი სიტყვა: „დასეივება“ → „შენახვა“.
    case glossary
    /// `"…"`, `“…”` or `«…»` around Georgian text instead of `„…“`; a quote without its pair.
    /// `"…"`, `“…”` ან `«…»` ქართული ტექსტის გარშემო `„…“`-ის ნაცვლად; ბრჭყალი წყვილის გარეშე.
    case quotes
    /// Latin or Cyrillic letters inside a Georgian word: `ქუთaისი`.
    /// ლათინური ან კირილიცის ასოები ქართულ სიტყვაში: `ქუთaისი`.
    case mixedScript = "mixed-script"
    /// The Georgian value is missing, empty, or has letters but no Georgian letter.
    /// ქართული მნიშვნელობა აკლია, ცარიელია, ან ასოები აქვს, მაგრამ ქართული არც ერთი.
    case untranslated
    /// `%@`, `%d`, `%1$@`, `{name}` differ between the source and the Georgian text. Can crash the app.
    /// `%@`, `%d`, `%1$@`, `{name}` განსხვავდება წყაროსა და ქართულ ტექსტს შორის. აპი შეიძლება გაითიშოს.
    case placeholders
    /// An em dash `—` in Georgian text; write a short hyphen. Off by default.
    /// em dash `—` ქართულ ტექსტში; დაწერე მოკლე დეფისი. ნაგულისხმევად გამორთულია.
    case emDash = "em-dash"

    /// The severity when the configuration does not set one.
    /// დონე, როცა კონფიგურაციაში მითითებული არ არის.
    public var defaultSeverity: LintSeverity {
        switch self {
        case .placeholders: .error
        case .emDash: .off
        case .glossary, .quotes, .mixedScript, .untranslated: .warning
        }
    }
}
