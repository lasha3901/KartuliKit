// Small shared views. / საერთო პატარა view-ები.

import KartuliCasing
import SwiftUI

/// One result: the API call in small monospaced type, then the value. The value can be selected and copied.
/// ერთი შედეგი: API-ს გამოძახება პატარა monospaced შრიფტით, შემდეგ მნიშვნელობა. მნიშვნელობის მონიშვნა და კოპირება შეიძლება.
struct ResultRow: View {
    let call: String
    let value: String

    init(_ call: String, _ value: String) {
        self.call = call
        self.value = value
    }

    init(_ call: String, _ value: String?) {
        self.init(call, value ?? "nil")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(call)
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
            Text(value.isEmpty ? " " : value)
                .font(.body)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 2)
    }
}

/// A text field for input, without autocorrection or automatic capitals.
/// შეყვანის ველი ავტოშესწორებისა და ავტომატური დიდი ასოების გარეშე.
struct InputField: View {
    let title: String
    @Binding var text: String
    var axis: Axis = .horizontal

    var body: some View {
        TextField(title, text: $text, axis: axis)
            .autocorrectionDisabled()
            #if os(iOS)
            .textInputAutocapitalization(.never)
            #endif
    }
}

/// A form section whose Georgian title is never turned into Mtavruli, even where the system uppercases headers.
/// ფორმის სექცია, რომლის ქართული სათაური მთავრულად არ გადაიქცევა, მაშინაც კი, როცა სისტემა სათაურებს ადიდებს.
struct DemoSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        Section {
            content
        } header: {
            KartuliText(title)
        }
    }
}

extension View {
    /// The grouped form style used on every screen; section titles keep Mkhedruli.
    /// ყველა ეკრანის ფორმის სტილი; სექციის სათაურები მხედრულად რჩება.
    func demoForm() -> some View {
        formStyle(.grouped)
            .georgianUppercasing(.preserve)
    }
}
