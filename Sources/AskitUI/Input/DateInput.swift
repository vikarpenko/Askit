import SwiftUI

struct DateInput: View {

    let title: String
    @Binding var value: String?

    @State private var date = Date()

    private let format = Date.ISO8601FormatStyle(timeZone: .current).year().month().day()

    var body: some View {
        HStack {
            if value != nil {
                DatePicker(title, selection: $date, displayedComponents: .date)
                    .labelsHidden()

                Spacer()

                Button("Clear") {
                    value = nil
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Clear date")
            } else {
                Button("Choose date") {
                    value = date.formatted(format)
                }
                .buttonStyle(.borderless)
                .accessibilityHint(title)
            }
        }
        .onChange(of: value, initial: true) {
            if let value, let parsed = try? Date(value, strategy: format) {
                date = parsed
            }
        }
        .onChange(of: date) {
            if value != nil {
                value = date.formatted(format)
            }
        }
    }
}

#Preview {
    @Previewable @State var value: String?

    Form {
        DateInput(title: "Your birthday", value: $value)
    }
}
