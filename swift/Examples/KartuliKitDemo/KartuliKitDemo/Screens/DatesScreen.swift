// KartuliDates: long dates, 24-hour time, relative time, month and weekday forms, durations.
// KartuliDates: თარიღი, 24-საათიანი დრო, ფარდობითი დრო, თვეებისა და კვირის დღეების ფორმები, ხანგრძლივობა.

import KartuliDates
import SwiftUI

struct DatesScreen: View {
    @State private var date = Date()
    @State private var month = KartuliMonth.november
    @State private var weekday = KartuliWeekday.sunday
    @State private var secondsText = "3930"

    var body: some View {
        Form {
            DemoSection("თარიღი") {
                DatePicker("თარიღი და დრო", selection: $date)
                ResultRow("kartuliFormatted()", date.kartuliFormatted())
                ResultRow("kartuliFormatted(includesTime: true)", date.kartuliFormatted(includesTime: true))
                ResultRow("kartuliFormatted(.dayMonthYear)", date.kartuliFormatted(.dayMonthYear))
                ResultRow("kartuliTime()", date.kartuliTime())
                ResultRow("kartuliWeekday().name()", date.kartuliWeekday().name())
            }
            DemoSection("მიმდინარე დროსთან მიმართებით") {
                // Re-evaluated every few seconds so „ახლახან“ turns into „1 წუთის წინ“ on its own.
                // ყოველ რამდენიმე წამში ახლდება, რომ „ახლახან“ თავისით გახდეს „1 წუთის წინ“.
                TimelineView(.periodic(from: .now, by: 5)) { context in
                    VStack(alignment: .leading, spacing: 8) {
                        ResultRow("kartuliRelative()", date.kartuliRelative(to: context.date))
                        ResultRow("kartuliRelative(numbers: .words)", date.kartuliRelative(to: context.date, numbers: .words))
                    }
                }
                HStack {
                    ForEach([("-1 დღე", -86400.0), ("-1 სთ", -3600.0), ("ახლა", 0.0), ("+1 სთ", 3600.0), ("+1 დღე", 86400.0)], id: \.0) { item in
                        Button(item.0) {
                            date = item.1 == 0 ? Date() : date.addingTimeInterval(item.1)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .font(.footnote)
            }
            DemoSection("თვე") {
                Picker("თვე", selection: $month) {
                    ForEach(KartuliMonth.allCases, id: \.self) { Text($0.name()).tag($0) }
                }
                ForEach(KartuliMonth.Form.allCases, id: \.self) { form in
                    ResultRow("name(.\(String(describing: form)))", month.name(form))
                }
            }
            DemoSection("კვირის დღე") {
                Picker("კვირის დღე", selection: $weekday) {
                    ForEach(KartuliWeekday.allCases, id: \.self) { Text($0.name()).tag($0) }
                }
                ForEach(KartuliWeekday.Form.allCases, id: \.self) { form in
                    ResultRow("name(.\(String(describing: form)))", weekday.name(form))
                }
            }
            DemoSection("ხანგრძლივობა") {
                InputField(title: "წამი", text: $secondsText)
                    #if os(iOS)
                    .keyboardType(.numberPad)
                    #endif
                if let seconds = Double(secondsText.filter { !$0.isWhitespace }) {
                    ResultRow("kartuliDuration(seconds:)", kartuliDuration(seconds: seconds))
                    ResultRow("kartuliDuration(seconds:style: .short)", kartuliDuration(seconds: seconds, style: .short))
                }
            }
        }
        .demoForm()
    }
}

#Preview { NavigationStack { DatesScreen() } }
