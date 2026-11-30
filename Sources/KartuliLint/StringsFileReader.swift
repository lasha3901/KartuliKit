// Reading `.strings` files.
// `.strings` ფაილების წაკითხვა.

import Foundation

/// Reads `"key" = "value";` pairs from a `.strings` file (UTF-8 or UTF-16), with comments.
///
/// კითხულობს `"key" = "value";` წყვილებს `.strings` ფაილიდან (UTF-8 ან UTF-16), კომენტარებით.
public enum StringsFileReader {
    /// One pair with its 1-based line. / ერთი წყვილი და მისი ხაზი (1-დან).
    public struct Pair: Sendable, Hashable {
        public var key: String
        public var value: String
        public var line: Int
    }

    /// Decodes the file's text: UTF-16 with a BOM, otherwise UTF-8, otherwise UTF-16.
    /// ფაილის ტექსტის გაშიფვრა: BOM-ით UTF-16, სხვა შემთხვევაში UTF-8, ან UTF-16.
    public static func text(of data: Data) throws -> String {
        let bytes = [UInt8](data.prefix(2))
        if bytes == [0xFF, 0xFE] || bytes == [0xFE, 0xFF], let text = String(data: data, encoding: .utf16) {
            return text
        }
        if let text = String(data: data, encoding: .utf8) { return text }
        if let text = String(data: data, encoding: .utf16) { return text }
        throw LintInputError("unknown text encoding")
    }

    /// All pairs in order. / ყველა წყვილი რიგით.
    public static func pairs(in text: String) throws -> [Pair] {
        var scanner = Scanner(Array(text))
        var result: [Pair] = []
        while true {
            try scanner.skipTrivia()
            guard !scanner.isAtEnd else { break }
            let line = scanner.line
            let key = try scanner.token()
            try scanner.skipTrivia()
            if scanner.peek == ";" {
                scanner.advance()
                result.append(Pair(key: key, value: key, line: line))
                continue
            }
            try scanner.expect("=")
            try scanner.skipTrivia()
            let value = try scanner.token()
            try scanner.skipTrivia()
            try scanner.expect(";")
            result.append(Pair(key: key, value: value, line: line))
        }
        return result
    }

    private struct Scanner {
        let characters: [Character]
        var index = 0
        var line = 1

        init(_ characters: [Character]) { self.characters = characters }

        var isAtEnd: Bool { index >= characters.count }
        var peek: Character? { isAtEnd ? nil : characters[index] }

        mutating func advance() {
            if characters[index] == "\n" || characters[index] == "\r\n" { line += 1 }
            index += 1
        }

        mutating func skipTrivia() throws {
            while let character = peek {
                if character.isWhitespace || character == "\u{FEFF}" {
                    advance()
                } else if character == "/", index + 1 < characters.count, characters[index + 1] == "*" {
                    let start = line
                    advance(); advance()
                    while !isAtEnd, !(characters[index] == "*" && index + 1 < characters.count && characters[index + 1] == "/") {
                        advance()
                    }
                    guard !isAtEnd else { throw LintInputError("line \(start): unterminated comment") }
                    advance(); advance()
                } else if character == "/", index + 1 < characters.count, characters[index + 1] == "/" {
                    while let next = peek, next != "\n", next != "\r\n" { advance() }
                } else {
                    return
                }
            }
        }

        mutating func expect(_ character: Character) throws {
            guard peek == character else {
                throw LintInputError("line \(line): expected `\(character)`")
            }
            advance()
        }

        mutating func token() throws -> String {
            guard let first = peek else { throw LintInputError("line \(line): unexpected end of file") }
            if first != "\"" {
                var word = ""
                while let character = peek, character.isLetter || character.isNumber || "_.-$:/".contains(character) {
                    word.append(character)
                    advance()
                }
                guard !word.isEmpty else { throw LintInputError("line \(line): expected a string") }
                return word
            }
            let start = line
            advance()
            var result = ""
            while let character = peek {
                advance()
                if character == "\"" { return result }
                if character == "\\" {
                    guard let escaped = peek else { break }
                    advance()
                    switch escaped {
                    case "n": result.append("\n")
                    case "t": result.append("\t")
                    case "r": result.append("\r")
                    case "U", "u":
                        var hex = ""
                        while hex.count < 4, let digit = peek, digit.isHexDigit { hex.append(digit); advance() }
                        if let code = UInt32(hex, radix: 16), let scalar = Unicode.Scalar(code) {
                            result.unicodeScalars.append(scalar)
                        }
                    default: result.append(escaped)
                    }
                } else {
                    result.append(character)
                }
            }
            throw LintInputError("line \(start): unterminated string")
        }
    }
}
