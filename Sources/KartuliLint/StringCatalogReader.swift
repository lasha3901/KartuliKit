// Reading Xcode string catalogs (`.xcstrings`).
// Xcode-ის string catalog-ების (`.xcstrings`) წაკითხვა.

import Foundation

/// Reads the Georgian strings from an Xcode string catalog, including plural and device variations.
///
/// კითხულობს ქართულ სტრიქონებს Xcode-ის string catalog-იდან, მრავლობითისა და მოწყობილობის ვარიაციებით.
public enum StringCatalogReader {
    /// Entries for `language`. Keys with `"shouldTranslate": false` are skipped.
    /// ჩანაწერები `language`-ისთვის. `"shouldTranslate": false` გასაღებები გამოტოვებულია.
    public static func entries(from data: Data, language: String = "ka") throws -> [LocalizedEntry] {
        let object: Any
        do {
            object = try JSONSerialization.jsonObject(with: data)
        } catch {
            throw LintInputError("invalid string catalog JSON (\(error.localizedDescription))")
        }
        guard let catalog = object as? [String: Any], let strings = catalog["strings"] as? [String: Any] else {
            throw LintInputError("not a string catalog: `strings` is missing")
        }
        let sourceLanguage = catalog["sourceLanguage"] as? String ?? "en"
        let lines = keyLines(String(decoding: data, as: UTF8.self))
        var result: [LocalizedEntry] = []
        for key in strings.keys.sorted(by: { (lines[$0] ?? 0, $0) < (lines[$1] ?? 0, $1) }) {
            let item = strings[key] as? [String: Any] ?? [:]
            if item["shouldTranslate"] as? Bool == false { continue }
            let localizations = item["localizations"] as? [String: Any] ?? [:]
            let line = lines[key] ?? 1
            let source = flatten(localizations[sourceLanguage])
            guard let georgian = localizations[language] else {
                let text = source[""] ?? key
                result.append(LocalizedEntry(key: key, source: text, sourceIsKey: source[""] == nil, value: nil, line: line))
                continue
            }
            let values = flatten(georgian)
            if values.isEmpty {
                result.append(LocalizedEntry(key: key, source: source[""] ?? key, sourceIsKey: source[""] == nil, value: nil, line: line))
            }
            for path in values.keys.sorted() {
                let sourceText = source[path] ?? source[otherPath(path)] ?? source[""] ?? source.values.first
                result.append(LocalizedEntry(
                    key: key,
                    variation: path.isEmpty ? nil : path,
                    source: sourceText ?? key,
                    sourceIsKey: sourceText == nil,
                    value: values[path],
                    line: line
                ))
            }
        }
        return result
    }

    /// `path → value` for a localization: `""` for the plain string, `plural.one`, `device.iphone`,
    /// `substitutions.files.plural.other`.
    private static func flatten(_ localization: Any?, prefix: String = "") -> [String: String] {
        guard let fields = localization as? [String: Any] else { return [:] }
        var result: [String: String] = [:]
        if let unit = fields["stringUnit"] as? [String: Any], let value = unit["value"] as? String {
            result[prefix] = value
        }
        func join(_ a: String, _ b: String) -> String { a.isEmpty ? b : "\(a).\(b)" }
        if let variations = fields["variations"] as? [String: Any] {
            for (kind, cases) in variations {
                for (name, nested) in cases as? [String: Any] ?? [:] {
                    result.merge(flatten(nested, prefix: join(join(prefix, kind), name))) { a, _ in a }
                }
            }
        }
        if let substitutions = fields["substitutions"] as? [String: Any] {
            for (name, nested) in substitutions {
                result.merge(flatten(nested, prefix: join(join(prefix, "substitutions"), name))) { a, _ in a }
            }
        }
        return result
    }

    private static func otherPath(_ path: String) -> String {
        var parts = path.split(separator: ".").map(String.init)
        guard !parts.isEmpty else { return path }
        parts[parts.count - 1] = "other"
        return parts.joined(separator: ".")
    }

    /// The line of each key: the least indented line that starts with `"key"` followed by `:`.
    static func keyLines(_ text: String) -> [String: Int] {
        var best: [String: (indent: Int, line: Int)] = [:]
        for (index, line) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            let indent = line.prefix { $0 == " " || $0 == "\t" }.count
            let rest = line.dropFirst(indent)
            guard rest.first == "\"", let (key, after) = jsonString(rest),
                  after.drop(while: { $0 == " " }).first == ":" else { continue }
            if let current = best[key], current.indent <= indent { continue }
            best[key] = (indent, index + 1)
        }
        return best.mapValues(\.line)
    }

    /// Decodes a JSON string literal at the start of `text`. / JSON სტრიქონის გაშიფვრა `text`-ის დასაწყისში.
    private static func jsonString(_ text: Substring) -> (String, Substring)? {
        var scalars = String.UnicodeScalarView()
        var index = text.index(after: text.startIndex)
        var pendingHigh: UInt32?
        while index < text.endIndex {
            let character = text[index]
            if character == "\"" {
                return (String(scalars), text[text.index(after: index)...])
            }
            if character == "\\" {
                index = text.index(after: index)
                guard index < text.endIndex else { return nil }
                switch text[index] {
                case "n": scalars.append("\n")
                case "t": scalars.append("\t")
                case "r": scalars.append("\r")
                case "b": scalars.append("\u{8}")
                case "f": scalars.append("\u{C}")
                case "u":
                    let start = text.index(after: index)
                    guard let end = text.index(start, offsetBy: 4, limitedBy: text.endIndex),
                          let code = UInt32(text[start..<end], radix: 16) else { return nil }
                    index = text.index(before: end)
                    if (0xD800...0xDBFF).contains(code) {
                        pendingHigh = code
                    } else if (0xDC00...0xDFFF).contains(code), let high = pendingHigh {
                        let value = 0x10000 + ((high - 0xD800) << 10) + (code - 0xDC00)
                        if let scalar = Unicode.Scalar(value) { scalars.append(scalar) }
                        pendingHigh = nil
                    } else if let scalar = Unicode.Scalar(code) {
                        scalars.append(scalar)
                    }
                default: scalars.append(contentsOf: String(text[index]).unicodeScalars)
                }
            } else {
                scalars.append(contentsOf: String(character).unicodeScalars)
            }
            index = text.index(after: index)
        }
        return nil
    }
}
