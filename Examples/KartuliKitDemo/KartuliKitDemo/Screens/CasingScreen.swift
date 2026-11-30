// KartuliCasing: uppercasing with or without Mtavruli, SwiftUI KartuliText.
// KartuliCasing: დიდი ასოები მთავრულით ან მის გარეშე, SwiftUI KartuliText.

import KartuliCasing
import SwiftUI

struct CasingScreen: View {
    @State private var text = "ბაღდათი Baghdati"
    @State private var preserve = false

    private var mode: GeorgianUppercasing { preserve ? .preserve : .mtavruli }

    var body: some View {
        Form {
            DemoSection("ტექსტი") {
                InputField(title: "ტექსტი", text: $text, axis: .vertical)
            }
            DemoSection("String") {
                ResultRow("uppercased()", text.uppercased())
                ResultRow("kartuliUppercased()", text.kartuliUppercased())
                ResultRow("kartuliUppercased(georgian: .preserve)", text.kartuliUppercased(georgian: .preserve))
                ResultRow("kartuliLowercased()", text.kartuliLowercased())
                ResultRow("containsMtavruli", String(text.containsMtavruli))
            }
            DemoSection("SwiftUI") {
                Toggle(".georgianUppercasing(.preserve)", isOn: $preserve)
                    .font(.callout.monospaced())
                VStack(alignment: .leading, spacing: 6) {
                    Text("Text + .textCase(.uppercase)")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                    Text(verbatim: text).textCase(.uppercase)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("KartuliText + .textCase(.uppercase)")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                    KartuliText(verbatim: text).textCase(.uppercase)
                }
                .georgianUppercasing(mode)
            }
        }
        .demoForm()
    }
}

#Preview { NavigationStack { CasingScreen() } }
