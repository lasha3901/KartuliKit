// KartuliTranslit: National romanization (2002) and keyboard layout fix.
// KartuliTranslit: ეროვნული რომანიზაცია (2002) და კლავიატურის განლაგების გასწორება.

import KartuliTranslit
import SwiftUI

struct TranslitScreen: View {
    @State private var georgian = "წყალტუბო"
    @State private var typed = "gamarjoba"

    var body: some View {
        Form {
            DemoSection("რომანიზაცია") {
                InputField(title: "ქართული ტექსტი", text: $georgian)
                ResultRow("romanized()", georgian.romanized())
                ResultRow("romanized(.nationalWithApostrophes)", georgian.romanized(.nationalWithApostrophes))
                ResultRow(
                    "romanized(KartuliRomanization(ejectiveMark: .typographicApostrophe))",
                    georgian.romanized(KartuliRomanization(ejectiveMark: .typographicApostrophe))
                )
            }
            DemoSection("კლავიატურის განლაგება") {
                InputField(title: "აკრეფილი ტექსტი", text: $typed)
                ResultRow("convertingKeyboardLayout(.latinToGeorgian)", typed.convertingKeyboardLayout(.latinToGeorgian))
                ResultRow("convertingKeyboardLayout(.georgianToLatin)", typed.convertingKeyboardLayout(.georgianToLatin))
            }
        }
        .demoForm()
    }
}

#Preview { NavigationStack { TranslitScreen() } }
