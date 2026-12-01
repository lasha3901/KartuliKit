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
                ResultRow("kartuliRomanized()", georgian.kartuliRomanized())
                ResultRow("kartuliRomanized(.nationalWithApostrophes)", georgian.kartuliRomanized(.nationalWithApostrophes))
                ResultRow(
                    "kartuliRomanized(KartuliRomanization(ejectiveMark: .typographicApostrophe))",
                    georgian.kartuliRomanized(KartuliRomanization(ejectiveMark: .typographicApostrophe))
                )
            }
            DemoSection("კლავიატურის განლაგება") {
                InputField(title: "აკრეფილი ტექსტი", text: $typed)
                ResultRow("kartuliKeyboardLayoutFixed(.latinToGeorgian)", typed.kartuliKeyboardLayoutFixed(.latinToGeorgian))
                ResultRow("kartuliKeyboardLayoutFixed(.georgianToLatin)", typed.kartuliKeyboardLayoutFixed(.georgianToLatin))
            }
        }
        .demoForm()
    }
}

#Preview { NavigationStack { TranslitScreen() } }
