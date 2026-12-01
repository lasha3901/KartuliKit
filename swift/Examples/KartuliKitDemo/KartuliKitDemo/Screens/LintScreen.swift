// KartuliLint: checks one translation by hand, or a whole .xcstrings / .strings file.
// KartuliLint: ერთი თარგმანის შემოწმება ხელით, ან მთლიანი .xcstrings / .strings ფაილის.

import KartuliLint
import SwiftUI
import UniformTypeIdentifiers

struct LintScreen: View {
    @State private var source = "Could not save %@"
    // Deliberately wrong sample: an anglicism, an em dash and straight quotes.
    // განზრახ არასწორი მაგალითი: ინგლისურიდან შემოსული სიტყვა, em dash და სწორი ბრჭყალები.
    @State private var georgian = "%@-ის დასეივება ვერ მოხერხდა — სცადე \"თავიდან\""
    @State private var builtinGlossary = true
    @State private var emDashWarning = true
    @State private var importing = false
    @State private var fileName: String?
    @State private var fileResult: Result<[LintDiagnostic], Error>?

    private var linter: KartuliLinter {
        KartuliLinter(configuration: LintConfiguration(
            severities: emDashWarning ? [.emDash: .warning] : [:],
            usesBuiltinGlossary: builtinGlossary
        ))
    }

    var body: some View {
        let findings = linter.check(georgian, source: source.isEmpty ? nil : source)
        Form {
            DemoSection("სტრიქონი") {
                InputField(title: "წყარო (English)", text: $source)
                InputField(title: "ქართული თარგმანი", text: $georgian, axis: .vertical)
            }
            DemoSection("პარამეტრები") {
                Toggle("usesBuiltinGlossary", isOn: $builtinGlossary).font(.callout.monospaced())
                Toggle("[.emDash: .warning]", isOn: $emDashWarning).font(.callout.monospaced())
            }
            DemoSection("შედეგი: \(findings.count)") {
                ForEach(Array(findings.enumerated()), id: \.offset) { _, finding in
                    FindingRow(severity: finding.severity, rule: finding.rule, message: finding.message)
                }
            }
            DemoSection("ფაილი") {
                Button {
                    importing = true
                } label: {
                    Label(".xcstrings ან .strings", systemImage: "doc.badge.plus")
                }
                if let fileName { ResultRow("lintFile(at:)", fileName) }
                switch fileResult {
                case .success(let diagnostics):
                    if diagnostics.isEmpty {
                        Label("შეცდომა არ არის", systemImage: "checkmark.circle").foregroundStyle(.green)
                    }
                    ForEach(Array(diagnostics.enumerated()), id: \.offset) { _, diagnostic in
                        FindingRow(
                            severity: diagnostic.severity,
                            rule: diagnostic.rule,
                            message: "\(diagnostic.key.map { "\($0): " } ?? "")\(diagnostic.message) (\(diagnostic.line))"
                        )
                    }
                case .failure(let error):
                    Text(String(describing: error)).foregroundStyle(.red)
                case nil:
                    EmptyView()
                }
            }
        }
        .demoForm()
        .fileImporter(isPresented: $importing, allowedContentTypes: [.item]) { result in
            switch result {
            case .success(let url):
                fileName = url.lastPathComponent
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                fileResult = Result { try linter.lintFile(at: url, displayPath: url.lastPathComponent) }
            case .failure(let error):
                fileResult = .failure(error)
            }
        }
    }
}

/// One lint finding with a severity icon. / ერთი შედეგი დონის ნიშნით.
private struct FindingRow: View {
    let severity: LintSeverity
    let rule: LintRule
    let message: String

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(rule.rawValue).font(.caption.monospaced()).foregroundStyle(.secondary)
                Text(message).textSelection(.enabled)
            }
        } icon: {
            Image(systemName: severity == .error ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(severity == .error ? .red : .orange)
        }
    }
}

#Preview { NavigationStack { LintScreen() } }
