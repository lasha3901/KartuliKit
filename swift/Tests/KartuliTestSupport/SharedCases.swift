// Loads the shared, language-neutral test cases and data tables from `rules/`.
// საერთო, ენაზე დამოუკიდებელი ტესტებისა და ცხრილების ჩატვირთვა `rules/`-დან.
//
// The same JSON files will be used by the TypeScript and Kotlin ports.
// იმავე JSON ფაილებს გამოიყენებს TypeScript-ისა და Kotlin-ის ვერსიებიც.
//
// Foundation is fine here: this target is only used by tests.
// Foundation აქ დასაშვებია: ამ target-ს მხოლოდ ტესტები იყენებს.

import Foundation
import Testing

/// A JSON value. / JSON მნიშვნელობა.
public enum JSONValue: Sendable, Hashable, Decodable, CustomStringConvertible {
    case string(String)
    case number(Double)
    case bool(Bool)
    case array([JSONValue])
    case object([String: JSONValue])
    case null

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() { self = .null }
        else if let value = try? container.decode(Bool.self) { self = .bool(value) }
        else if let value = try? container.decode(Double.self) { self = .number(value) }
        else if let value = try? container.decode(String.self) { self = .string(value) }
        else if let value = try? container.decode([JSONValue].self) { self = .array(value) }
        else { self = .object(try container.decode([String: JSONValue].self)) }
    }

    /// The string, or `nil`. / სტრიქონი, ან `nil`.
    public var string: String? { if case .string(let value) = self { value } else { nil } }
    /// The boolean, or `nil`. / ლოგიკური მნიშვნელობა, ან `nil`.
    public var bool: Bool? { if case .bool(let value) = self { value } else { nil } }
    /// The whole number, or `nil`. / მთელი რიცხვი, ან `nil`.
    public var int: Int? {
        if case .number(let value) = self, let int = Int(exactly: value) { int } else { nil }
    }
    /// The array, or `nil`. / მასივი, ან `nil`.
    public var array: [JSONValue]? { if case .array(let value) = self { value } else { nil } }
    /// The object, or `nil`. / ობიექტი, ან `nil`.
    public var object: [String: JSONValue]? { if case .object(let value) = self { value } else { nil } }

    /// A member of an object. / ობიექტის წევრი.
    public subscript(key: String) -> JSONValue? { object?[key] }

    public var description: String {
        switch self {
        case .string(let value): "\"\(value)\""
        case .number(let value): Int(exactly: value).map(String.init) ?? String(value)
        case .bool(let value): String(value)
        case .array(let values): "[" + values.map(\.description).joined(separator: ", ") + "]"
        case .object(let members):
            "{" + members.sorted { $0.key < $1.key }.map { "\($0.key): \($0.value)" }.joined(separator: ", ") + "}"
        case .null: "null"
        }
    }
}

/// One shared test case: `input` with `options` must give `expected`.
/// ერთი საერთო ტესტი: `input`-მა `options`-ით უნდა მოგვცეს `expected`.
public struct SharedCase: Sendable, Decodable, CustomTestStringConvertible {
    public let input: JSONValue
    public let options: [String: JSONValue]
    public let expected: JSONValue
    /// `true` for a ⚠️ provisional value. / `true` ⚠️ წინასწარი მნიშვნელობისთვის.
    public let provisional: Bool
    public let note: String?

    enum CodingKeys: String, CodingKey { case input, options, expected, provisional, note }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        input = try container.decode(JSONValue.self, forKey: .input)
        options = try container.decodeIfPresent([String: JSONValue].self, forKey: .options) ?? [:]
        expected = try container.decode(JSONValue.self, forKey: .expected)
        provisional = try container.decodeIfPresent(Bool.self, forKey: .provisional) ?? false
        note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    public var testDescription: String {
        options.isEmpty ? "\(input) → \(expected)" : "\(input) \(JSONValue.object(options)) → \(expected)"
    }
}

/// A test case file in `rules/tests/<module>/<name>.json`.
/// ტესტების ფაილი `rules/tests/<module>/<name>.json`-ში.
public struct SharedCaseFile: Sendable, Decodable {
    public let function: String
    public let cases: [SharedCase]
}

public enum SharedRules {
    /// The `rules/` folder of the repository. / რეპოზიტორიის `rules/` საქაღალდე.
    public static let root: URL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()  // KartuliTestSupport
        .deletingLastPathComponent()  // Tests
        .deletingLastPathComponent()  // swift
        .deletingLastPathComponent()  // repository / რეპოზიტორია
        .appendingPathComponent("rules")

    /// Reads `rules/<path>.json`. Stops the test run if the file is missing or broken.
    /// კითხულობს `rules/<path>.json`-ს. ფაილი თუ არ არის ან გაფუჭებულია, ტესტები ჩერდება.
    public static func json(_ path: String) -> JSONValue {
        let url = root.appendingPathComponent(path + ".json")
        do {
            return try JSONDecoder().decode(JSONValue.self, from: Data(contentsOf: url))
        } catch {
            fatalError("Cannot read \(url.path): \(error)")
        }
    }

    /// The cases of `rules/tests/<path>.json`. / `rules/tests/<path>.json`-ის ტესტები.
    public static func cases(_ path: String) -> [SharedCase] {
        let url = root.appendingPathComponent("tests/" + path + ".json")
        do {
            let file = try JSONDecoder().decode(SharedCaseFile.self, from: Data(contentsOf: url))
            precondition(!file.cases.isEmpty, "No cases in \(url.path)")
            return file.cases
        } catch {
            fatalError("Cannot read \(url.path): \(error)")
        }
    }
}
