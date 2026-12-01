// One localized string read from a file.
// ფაილიდან წაკითხული ერთი ლოკალიზებული სტრიქონი.

/// One Georgian string with its source string and position.
///
/// ერთი ქართული სტრიქონი, მისი წყარო სტრიქონი და მდებარეობა.
public struct LocalizedEntry: Sendable, Hashable {
    /// The localization key. / ლოკალიზაციის გასაღები.
    public var key: String
    /// The variation path in a string catalog, for example `plural.one`. / ვარიაციის გზა, მაგალითად `plural.one`.
    public var variation: String?
    /// The source (usually English) string, if known. / წყარო (ჩვეულებრივ ინგლისური) სტრიქონი, თუ ცნობილია.
    public var source: String?
    /// `true` when ``source`` is the key itself (a catalog entry without a source-language value).
    /// `true`, როცა ``source`` თვითონ გასაღებია.
    public var sourceIsKey: Bool
    /// The Georgian string, or `nil` when it is missing. / ქართული სტრიქონი, ან `nil`, თუ აკლია.
    public var value: String?
    /// The 1-based line in the file. / ხაზი ფაილში (1-დან).
    public var line: Int

    /// Creates an entry, for example from a file format of your own. / ქმნის ჩანაწერს, მაგალითად საკუთარი ფორმატიდან.
    ///
    /// - Parameters:
    ///   - key: See ``key``. / იხ. ``key``.
    ///   - variation: See ``variation``. / იხ. ``variation``.
    ///   - source: See ``source``. / იხ. ``source``.
    ///   - sourceIsKey: See ``sourceIsKey``. / იხ. ``sourceIsKey``.
    ///   - value: See ``value``. / იხ. ``value``.
    ///   - line: See ``line``. / იხ. ``line``.
    public init(key: String, variation: String? = nil, source: String?, sourceIsKey: Bool = false, value: String?, line: Int) {
        self.key = key
        self.variation = variation
        self.source = source
        self.sourceIsKey = sourceIsKey
        self.value = value
        self.line = line
    }

    /// `key` or `key/variation`, as shown in diagnostics. / `key` ან `key/variation`, როგორც შედეგებში ჩანს.
    public var displayKey: String {
        variation.map { "\(key)/\($0)" } ?? key
    }
}
