// KartuliTranslit: Latin transliteration (2002 national standard) and keyboard layout fix.
// KartuliTranslit: ლათინური ტრანსლიტერაცია (2002 წლის ეროვნული სტანდარტი) და კლავიატურის განლაგების გასწორება.

import KartuliTranslit
import SwiftUI

struct TranslitScreen: View {
    @State private var georgian = "წყალტუბო"
    @State private var typed = "gamarjoba"

    var body: some View {
        Form {
            DemoSection("ქართულიდან ლათინურად") {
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
