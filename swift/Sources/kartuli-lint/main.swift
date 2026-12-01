// kartuli-lint: checks Georgian translations in .xcstrings and .strings files.
// kartuli-lint: ამოწმებს ქართულ თარგმანებს .xcstrings და .strings ფაილებში.
//
// Exit code: 0 no errors, 1 errors found, 2 bad input.
// გასვლის კოდი: 0 - შეცდომა არ არის, 1 - არის, 2 - არასწორი შეყვანა.

import Foundation
import KartuliLint

let usage = """
    Usage: kartuli-lint [options] <file or folder>...

    Checks Georgian translations in .xcstrings files and in <language>.lproj/*.strings files.

    Options:
      --config <path>     configuration file (default: .kartuli-lint.json in the current folder, if present)
      --format text|json  output format (default: text, in Xcode's format)
      --builtin-glossary  also use the built-in glossary
      --stamp <path>      write this file when there are no errors (used by the build plugin)
      --version           print the version
      -h, --help          print this help

    Exit code: 0 no errors, 1 errors found, 2 bad input.
    """

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("kartuli-lint: \(message)\n".utf8))
    exit(2)
}

var paths: [String] = []
var configPath: String?
var format = "text"
var builtinGlossary = false
var stampPath: String?
var arguments = CommandLine.arguments.dropFirst()
while let argument = arguments.popFirst() {
    switch argument {
    case "-h", "--help":
        print(usage)
        exit(0)
    case "--version":
        print("kartuli-lint 0.2.0-dev")
        exit(0)
    case "--config":
        guard let value = arguments.popFirst() else { fail("--config needs a path") }
        configPath = value
    case "--format":
        guard let value = arguments.popFirst(), value == "text" || value == "json" else {
            fail("--format must be text or json")
        }
        format = value
    case "--builtin-glossary":
        builtinGlossary = true
    case "--stamp":
        guard let value = arguments.popFirst() else { fail("--stamp needs a path") }
        stampPath = value
    default:
        if argument.hasPrefix("-") { fail("unknown option \(argument)\n\n\(usage)") }
        paths.append(argument)
    }
}
guard !paths.isEmpty else { fail("no files given\n\n\(usage)") }

var configuration = LintConfiguration()
do {
    if let configPath {
        configuration = try LintConfiguration(contentsOf: URL(fileURLWithPath: configPath))
    } else if FileManager.default.fileExists(atPath: ".kartuli-lint.json") {
        configuration = try LintConfiguration(contentsOf: URL(fileURLWithPath: ".kartuli-lint.json"))
    }
} catch {
    fail("\(error)")
}
if builtinGlossary { configuration.usesBuiltinGlossary = true }

let linter = KartuliLinter(configuration: configuration)
var diagnostics: [LintDiagnostic] = []
for path in paths {
    guard FileManager.default.fileExists(atPath: path) else { fail("\(path): no such file or folder") }
    let root = URL(fileURLWithPath: path)
    let files = linter.localizationFiles(in: root)
    for file in files {
        // Show paths as the user typed them. / გზები ისე, როგორც მომხმარებელმა დაწერა.
        var display = file.path
        if file.path.hasPrefix(root.path + "/") {
            display = (path.hasSuffix("/") ? path : path + "/") + file.path.dropFirst(root.path.count + 1)
        } else if file.path == root.path {
            display = path
        }
        do {
            diagnostics += try linter.lintFile(at: file, displayPath: display)
        } catch {
            fail("\(display): \(error)")
        }
    }
}

if format == "json" {
    let items: [[String: Any]] = diagnostics.map {
        var item: [String: Any] = ["file": $0.file, "line": $0.line, "severity": $0.severity.rawValue,
                                   "rule": $0.rule.rawValue, "message": $0.message]
        if let key = $0.key { item["key"] = key }
        return item
    }
    let data = try JSONSerialization.data(withJSONObject: items, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
    print(String(decoding: data, as: UTF8.self))
} else {
    for diagnostic in diagnostics { print(diagnostic) }
    let errors = diagnostics.filter { $0.severity == .error }.count
    let warnings = diagnostics.filter { $0.severity == .warning }.count
    FileHandle.standardError.write(Data("kartuli-lint: \(errors) error(s), \(warnings) warning(s)\n".utf8))
}
let hasErrors = diagnostics.contains { $0.severity == .error }
if let stampPath, !hasErrors {
    // Lets the build system skip the check until a localization file changes.
    // build სისტემა შემოწმებას გამოტოვებს, სანამ ლოკალიზაციის ფაილი არ შეიცვლება.
    _ = FileManager.default.createFile(atPath: stampPath, contents: Data("ok\n".utf8))
}
exit(hasErrors ? 1 : 0)
