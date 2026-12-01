// KartuliKit demo: one screen per module, live input and output.
// KartuliKit-ის დემო: თითო ეკრანი თითო მოდულზე, ცოცხალი შეყვანა და შედეგი.

import SwiftUI

@main
struct KartuliKitDemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        #if os(macOS)
        .defaultSize(width: 980, height: 680)
        #endif
    }
}
