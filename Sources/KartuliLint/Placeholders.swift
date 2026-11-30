// Format placeholders: `%@`, `%d`, `%1$@`, `%#@files@`, `{name}`.
// ფორმატის placeholder-ები: `%@`, `%d`, `%1$@`, `%#@files@`, `{name}`.

/// A placeholder in a localized string. / placeholder ლოკალიზებულ სტრიქონში.
public struct Placeholder: Sendable, Hashable, CustomStringConvertible {
    /// The text as written (`%1$@`). / ტექსტი, როგორც წერია (`%1$@`).
    public var text: String
    /// The argument number: explicit (`%2$d` → 2) or counted in order. `nil` for `{name}`.
    /// არგუმენტის ნომერი: მითითებული (`%2$d` → 2) ან რიგით დათვლილი. `{name}`-ისთვის `nil`.
    public var position: Int?
    /// The type that must match: `@`, `d`, `lld`, `f`, `#@files@`, `{name}`. `%i` counts as `%d`.
    /// ტიპი, რომელიც უნდა ემთხვეოდეს: `@`, `d`, `lld`, `f`, `#@files@`, `{name}`. `%i` = `%d`.
    public var type: String

    public var description: String { text }

    /// All placeholders in `text`, in order. `%%` is a literal percent sign, not a placeholder.
    /// ყველა placeholder `text`-ში, რიგით. `%%` პროცენტის ნიშანია და არა placeholder.
    ///
    /// ```swift
    /// Placeholder.all(in: "%1$@: %2$lld ფაილი, 50%%").map(\.type)  // ["@", "lld"]
    /// ```
    public static func all(in text: String) -> [Placeholder] {
        let characters = Array(text)
        var result: [Placeholder] = []
        var counter = 0
        var index = 0
        while index < characters.count {
            let character = characters[index]
            if character == "%" {
                if index + 1 < characters.count, characters[index + 1] == "%" {
                    index += 2
                    continue
                }
                if let (placeholder, end) = format(characters, at: index, counter: &counter) {
                    result.append(placeholder)
                    index = end
                    continue
                }
            } else if character == "{", let (placeholder, end) = named(characters, at: index) {
                result.append(placeholder)
                index = end
                continue
            }
            index += 1
        }
        return result
    }

    /// Ranges are removed from the text by the linter before checking letters.
    static func removing(from text: String) -> String {
        var output = text
        for placeholder in all(in: text) {
            if let range = output.range(of: placeholder.text) {
                output.replaceSubrange(range, with: " ")
            }
        }
        return output
    }

    private static func format(_ c: [Character], at start: Int, counter: inout Int) -> (Placeholder, Int)? {
        var i = start + 1
        func digits() -> Int? {
            var value = 0
            var found = false
            while i < c.count, let digit = c[i].wholeNumberValue, c[i].isASCII {
                value = value * 10 + digit
                found = true
                i += 1
            }
            return found ? value : nil
        }
        // Positional `n$`. / პოზიციური `n$`.
        var position: Int?
        let save = i
        if let number = digits(), i < c.count, c[i] == "$" {
            position = number
            i += 1
        } else {
            i = save
        }
        // `%#@name@` (plural substitution). / `%#@name@` (მრავლობითის ჩანაცვლება).
        if i + 1 < c.count, c[i] == "#", c[i + 1] == "@" {
            var j = i + 2
            while j < c.count, c[j] != "@", c[j].isLetter || c[j].isNumber || c[j] == "_" { j += 1 }
            guard j < c.count, c[j] == "@", j > i + 2 else { return nil }
            let name = String(c[(i + 2)..<j])
            if position == nil { counter += 1; position = counter }
            return (Placeholder(text: String(c[start...j]), position: position, type: "#@\(name)@"), j + 1)
        }
        while i < c.count, "-+ 0#'".contains(c[i]) { i += 1 }
        if i < c.count, c[i] == "*" { i += 1 } else { _ = digits() }
        if i < c.count, c[i] == "." {
            i += 1
            if i < c.count, c[i] == "*" { i += 1 } else { _ = digits() }
        }
        var length = ""
        for candidate in ["hh", "ll", "h", "l", "q", "L", "z", "t", "j"] {
            let chars = Array(candidate)
            if i + chars.count <= c.count, Array(c[i..<(i + chars.count)]) == chars {
                length = candidate
                i += chars.count
                break
            }
        }
        guard i < c.count, "@dDiuUxXoOfFeEgGcCsSpaA".contains(c[i]) else { return nil }
        var conversion = String(c[i])
        if conversion == "i" { conversion = "d" }
        if position == nil { counter += 1; position = counter }
        return (Placeholder(text: String(c[start...i]), position: position, type: length + conversion), i + 1)
    }

    private static func named(_ c: [Character], at start: Int) -> (Placeholder, Int)? {
        var j = start + 1
        guard j < c.count, c[j].isASCII, c[j].isLetter || c[j] == "_" else { return nil }
        while j < c.count, c[j].isASCII, c[j].isLetter || c[j].isNumber || c[j] == "_" { j += 1 }
        guard j < c.count, c[j] == "}" else { return nil }
        let text = String(c[start...j])
        return (Placeholder(text: text, position: nil, type: text), j + 1)
    }
}
