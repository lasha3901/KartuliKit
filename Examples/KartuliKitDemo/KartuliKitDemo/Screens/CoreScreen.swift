// KartuliCore: scripts, mixed-script words, conversion, normalization.
// KartuliCore: დამწერლობები, შერეული სიტყვები, გადაყვანა, ნორმალიზაცია.

import KartuliCore
import SwiftUI

struct CoreScreen: View {
    @State private var text = "თბილისი და ქუთaისი"

    private var scripts: String {
        let names = text.kartuliScripts.map(\.rawValue).sorted()
        return names.isEmpty ? "[]" : names.joined(separator: ", ")
    }

    var body: some View {
        Form {
            DemoSection("ტექსტი") {
                InputField(title: "ტექსტი", text: $text, axis: .vertical)
            }
            DemoSection("ანალიზი") {
                ResultRow("kartuliScripts", scripts)
                ResultRow("dominantKartuliScript", text.dominantKartuliScript?.rawValue)
                ResultRow("containsGeorgian", String(text.containsGeorgian))
                ResultRow("mixedScriptWords", text.mixedScriptWords.map(String.init).joined(separator: ", "))
            }
            DemoSection("გადაყვანა") {
                ResultRow("mkhedruliToMtavruli()", text.mkhedruliToMtavruli())
                ResultRow("mtavruliToMkhedruli()", text.mtavruliToMkhedruli())
                ResultRow("mkhedruliToAsomtavruli()", text.mkhedruliToAsomtavruli())
                ResultRow("toMkhedruli()", text.toMkhedruli())
            }
            DemoSection("ნორმალიზაცია") {
                ResultRow("kartuliNormalized()", text.kartuliNormalized())
                ResultRow(
                    "kartuliNormalized([.mtavruliToMkhedruli, .khutsuriToMkhedruli, .removeInvisibles, .collapseWhitespace])",
                    text.kartuliNormalized([.mtavruliToMkhedruli, .khutsuriToMkhedruli, .removeInvisibles, .collapseWhitespace])
                )
            }
            DemoSection("მაგალითები") {
                ForEach(["თბილისი და ქუთaისი", "ᲗᲑᲘᲚᲘᲡᲘ", "ႧႡႨႪႨႱႨ", "Tbilisi"], id: \.self) { sample in
                    Button(sample) { text = sample }
                }
            }
        }
        .demoForm()
    }
}

#Preview { NavigationStack { CoreScreen() } }
