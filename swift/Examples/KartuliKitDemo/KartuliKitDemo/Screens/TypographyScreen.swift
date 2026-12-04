// KartuliTypography: Georgian quotes „…“, issues and word count.
// KartuliTypography: ქართული ბრჭყალები „…“, შეცდომები და სიტყვების რაოდენობა.

import KartuliTypography
import SwiftUI

struct TypographyScreen: View {
    @State private var text = "აპი \"Right of Way - საგზაო წესები\" და ღილაკი \"Save\""
    @State private var word = "ბაგრატის ტაძარი"

    var body: some View {
        let issues = text.kartuliTypographyIssues
        Form {
            DemoSection("ტექსტი") {
                InputField(title: "ტექსტი", text: $text, axis: .vertical)
                ResultRow("kartuliTypographyFixed()", text.kartuliTypographyFixed())
                ResultRow("kartuliWordCount", String(text.kartuliWordCount))
            }
            DemoSection("გამოვლენილი შეცდომები: \(issues.count)") {
                ForEach(Array(issues.enumerated()), id: \.offset) { _, issue in
                    LabeledContent {
                        Text("\(String(issue.found)) → \(issue.suggestion.map { String($0) } ?? "?")")
                    } label: {
                        Text(".\(String(describing: issue.kind))  @\(issue.offset)")
                            .font(.callout.monospaced())
                    }
                }
            }
            DemoSection("ბრჭყალებში ჩასმა") {
                InputField(title: "სიტყვა", text: $word)
                ResultRow("kartuliQuoted()", word.kartuliQuoted())
            }
        }
        .demoForm()
    }
}

#Preview { NavigationStack { TypographyScreen() } }
