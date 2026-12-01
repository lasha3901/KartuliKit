// Reading glossaries from JSON and YAML.
// გლოსარის წაკითხვა JSON-იდან და YAML-იდან.

import Foundation

/// An error in a configuration or glossary file. / შეცდომა კონფიგურაციის ან გლოსარის ფაილში.
public struct LintInputError: Error, Sendable, Hashable, CustomStringConvertible {
    /// What is wrong, with the file name. / რა არის არასწორი, ფაილის სახელით.
    public var message: String
    /// Creates an error. / ქმნის შეცდომას.
    ///
    /// - Parameter message: What is wrong. / რა არის არასწორი.
    public init(_ message: String) { self.message = message }
    /// The message. / შეტყობინება.
    public var description: String { message }
}

extension Glossary {
    /// Reads a glossary file: `.json`, or `.yaml` / `.yml`.
    /// კითხულობს გლოსარის ფაილს: `.json`, ან `.yaml` / `.yml`.
    ///
    /// - Parameter url: The glossary file. / გლოსარის ფაილი.
    /// - Throws: ``LintInputError`` for a file that cannot be read or parsed. / ``LintInputError``, თუ ფაილი ვერ იკითხება.
    public init(contentsOf url: URL) throws {
        let data = try Data(contentsOf: url)
        switch url.pathExtension.lowercased() {
        case "yaml", "yml":
            guard let text = String(data: data, encoding: .utf8) else {
                throw LintInputError("\(url.path): not UTF-8")
            }
            try self.init(yaml: text)
        default:
            try self.init(json: data)
        }
    }

    /// JSON: a list of `{"avoid": "…" or ["…"], "use": "…", "note": "…"}`, or `{"glossary": [ … ]}`.
    /// JSON: `{"avoid": "…" ან ["…"], "use": "…", "note": "…"}`-ების სია, ან `{"glossary": [ … ]}`.
    ///
    /// - Parameter data: The JSON. / JSON.
    /// - Throws: ``LintInputError`` for invalid JSON or an entry without `avoid` or `use`. / ``LintInputError`` არასწორი JSON-ისთვის ან ჩანაწერისთვის `avoid`-ის ან `use`-ის გარეშე.
    public init(json data: Data) throws {
        let object: Any
        do {
            object = try JSONSerialization.jsonObject(with: data)
        } catch {
            throw LintInputError("glossary: invalid JSON (\(error.localizedDescription))")
        }
        let list = (object as? [String: Any])?["glossary"] ?? object
        try self.init(jsonList: list)
    }

    init(jsonList list: Any) throws {
        guard let items = list as? [Any] else { throw LintInputError("glossary: expected a list of entries") }
        self.init(try items.enumerated().map { index, item in
            guard let fields = item as? [String: Any] else {
                throw LintInputError("glossary entry \(index + 1): expected an object")
            }
            return try Self.entry(fields, index: index)
        })
    }

    /// A small YAML subset: a list of entries with `avoid`, `use` and `note`. `avoid` is one value,
    /// an inline list `[a, b]`, or an indented `- a` list. Comments start with `#`.
    ///
    /// YAML-ის პატარა ნაწილი: ჩანაწერების სია `avoid`, `use` და `note` ველებით. `avoid` ერთი მნიშვნელობაა,
    /// სია `[a, b]`, ან ჩაწეული `- a` სია. კომენტარი `#`-ით იწყება.
    ///
    /// ```yaml
    /// - avoid: "ავარი*"
    ///   use: "საგზაო შემთხვევა"
    /// - avoid: [დასეივებ*, სეივ*]
    ///   use: შენახვა
    /// ```
    ///
    /// - Parameter text: The YAML text. / YAML ტექსტი.
    /// - Throws: ``LintInputError`` for a line it cannot read or an entry without `avoid` or `use`. / ``LintInputError`` წაუკითხავი ხაზისთვის ან ჩანაწერისთვის `avoid`-ის ან `use`-ის გარეშე.
    public init(yaml text: String) throws {
        var items: [[String: Any]] = []
        var lastKey: String?
        var entryIndent: Int?
        for (number, rawLine) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            let line = Self.stripComment(String(rawLine))
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed == "glossary:" || trimmed == "---" { continue }
            let indent = line.prefix { $0 == " " }.count
            var body = trimmed
            if body.hasPrefix("- ") || body == "-" {
                body = String(body.dropFirst()).trimmingCharacters(in: .whitespaces)
                if entryIndent == nil { entryIndent = indent }
                if let entryIndent, indent > entryIndent, let key = lastKey, !items.isEmpty {
                    // An item of an indented list under `avoid:`. / ჩაწეული სიის ელემენტი `avoid:`-ის ქვეშ.
                    var list = items[items.count - 1][key] as? [String] ?? []
                    list.append(Self.scalar(body))
                    items[items.count - 1][key] = list
                    continue
                }
                items.append([:])
                if body.isEmpty { continue }
            }
            guard !items.isEmpty, let colon = body.firstIndex(of: ":") else {
                throw LintInputError("glossary YAML line \(number + 1): expected `- avoid: …` or `key: value`")
            }
            let key = body[..<colon].trimmingCharacters(in: .whitespaces)
            let value = body[body.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            lastKey = key
            if value.isEmpty {
                items[items.count - 1][key] = [String]()
            } else if value.hasPrefix("[") && value.hasSuffix("]") {
                items[items.count - 1][key] = value.dropFirst().dropLast()
                    .split(separator: ",").map { Self.scalar($0.trimmingCharacters(in: .whitespaces)) }
            } else {
                items[items.count - 1][key] = Self.scalar(value)
            }
        }
        self.init(try items.enumerated().map { try Self.entry($1, index: $0) })
    }

    private static func entry(_ fields: [String: Any], index: Int) throws -> GlossaryEntry {
        let avoid: [String]
        if let single = fields["avoid"] as? String {
            avoid = [single]
        } else if let list = fields["avoid"] as? [String], !list.isEmpty {
            avoid = list
        } else {
            throw LintInputError("glossary entry \(index + 1): `avoid` is missing")
        }
        guard let use = fields["use"] as? String else {
            throw LintInputError("glossary entry \(index + 1): `use` is missing")
        }
        return GlossaryEntry(avoid: avoid, use: use, note: fields["note"] as? String)
    }

    private static func scalar(_ value: String) -> String {
        if value.count >= 2, let first = value.first, first == "\"" || first == "'", value.last == first {
            return String(value.dropFirst().dropLast())
        }
        return value
    }

    private static func stripComment(_ line: String) -> String {
        var quote: Character?
        for index in line.indices {
            let character = line[index]
            if let open = quote {
                if character == open { quote = nil }
            } else if character == "\"" || character == "'" {
                quote = character
            } else if character == "#", index == line.startIndex || line[line.index(before: index)] == " " {
                return String(line[..<index])
            }
        }
        return line
    }
}
