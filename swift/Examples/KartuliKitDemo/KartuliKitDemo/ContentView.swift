// Sidebar with the modules and the selected module's screen.
// გვერდითი პანელი მოდულებით და არჩეული მოდულის ეკრანი.

import SwiftUI

/// One KartuliKit module shown in the sidebar. / ერთი მოდული გვერდით პანელში.
enum DemoModule: String, CaseIterable, Identifiable, Hashable {
    case core, casing, translit, numbers, search, typography, dates, format, lint

    var id: Self { self }

    /// The title in the sidebar. / სათაური გვერდით პანელში.
    var title: String {
        switch self {
        case .core: "დამწერლობა"
        case .casing: "მთავრული"
        case .translit: "ტრანსლიტერაცია"
        case .numbers: "რიცხვები"
        case .search: "ძებნა"
        case .typography: "ტიპოგრაფია"
        case .dates: "თარიღი და დრო"
        case .format: "ფასი და ტელეფონი"
        case .lint: "თარგმანების შემოწმება"
        }
    }

    /// The Swift module name. / Swift მოდულის სახელი.
    var moduleName: String {
        switch self {
        case .core: "KartuliCore"
        case .casing: "KartuliCasing"
        case .translit: "KartuliTranslit"
        case .numbers: "KartuliNumbers"
        case .search: "KartuliSearch"
        case .typography: "KartuliTypography"
        case .dates: "KartuliDates"
        case .format: "KartuliFormat"
        case .lint: "KartuliLint"
        }
    }

    /// SF Symbol. / SF Symbol.
    var symbol: String {
        switch self {
        case .core: "character.textbox"
        case .casing: "textformat.size"
        case .translit: "character.bubble"
        case .numbers: "number"
        case .search: "magnifyingglass"
        case .typography: "quote.opening"
        case .dates: "calendar"
        case .format: "creditcard"
        case .lint: "checkmark.seal"
        }
    }

    @MainActor @ViewBuilder
    var screen: some View {
        switch self {
        case .core: CoreScreen()
        case .casing: CasingScreen()
        case .translit: TranslitScreen()
        case .numbers: NumbersScreen()
        case .search: SearchScreen()
        case .typography: TypographyScreen()
        case .dates: DatesScreen()
        case .format: FormatScreen()
        case .lint: LintScreen()
        }
    }
}

struct ContentView: View {
    // On the Mac the first module is open at launch; on iPhone the list comes first.
    // Mac-ზე გაშვებისას პირველი მოდული იხსნება; iPhone-ზე ჯერ სია ჩანს.
    #if os(macOS)
    @State private var selection: DemoModule? = .core
    #else
    @State private var selection: DemoModule?
    #endif

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                Section {
                    ForEach(DemoModule.allCases) { module in
                        NavigationLink(value: module) {
                            Label {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(module.title)
                                    Text(module.moduleName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            } icon: {
                                Image(systemName: module.symbol)
                            }
                        }
                    }
                } footer: {
                    Link("kartulikit.lashasoft.com", destination: URL(string: "https://kartulikit.lashasoft.com")!)
                        .font(.footnote)
                }
            }
            .navigationTitle("KartuliKit")
            #if os(macOS)
            .navigationSplitViewColumnWidth(min: 220, ideal: 240)
            #endif
        } detail: {
            if let selection {
                NavigationStack {
                    selection.screen
                        .navigationTitle(selection.title)
                        #if os(iOS)
                        .navigationBarTitleDisplayMode(.inline)
                        #endif
                }
                .id(selection)
            } else {
                ContentUnavailableView("აირჩიე მოდული", systemImage: "sidebar.left")
            }
        }
    }
}

#Preview {
    ContentView()
}
