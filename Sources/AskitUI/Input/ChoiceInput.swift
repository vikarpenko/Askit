import SwiftUI
import Askit

struct ChoiceInput: View {

    struct Option: Identifiable {
        let id: String
        let title: String
        var isExclusive = false
    }

    let options: [Option]
    var allowsMultiple = false
    var allowsOther = false

    @Binding var selection: [String]
    @Binding var otherText: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(allOptions) { option in
                Button {
                    toggle(option)
                } label: {
                    Label(option.title, systemImage: icon(for: option))
                        .foregroundStyle(.primary)
                }
                .buttonStyle(.borderless)
            }

            if selection.contains(FormSession.otherChoiceId) {
                TextField("Please specify", text: $otherText)
            }
        }
    }

    private var allOptions: [Option] {
        allowsOther ? options + [Option(id: FormSession.otherChoiceId, title: "Other")] : options
    }

    private func icon(for option: Option) -> String {
        let isSelected = selection.contains(option.id)
        if allowsMultiple {
            return isSelected ? "checkmark.square.fill" : "square"
        }
        return isSelected ? "largecircle.fill.circle" : "circle"
    }

    private func toggle(_ option: Option) {
        if selection.contains(option.id) {
            selection.removeAll { $0 == option.id }
            return
        }

        if !allowsMultiple || option.isExclusive {
            selection = [option.id]
            return
        }

        selection.removeAll { id in
            options.contains { $0.id == id && $0.isExclusive }
        }

        selection.append(option.id)
    }
}

#Preview {
    @Previewable @State var single: [String] = []
    @Previewable @State var multiple: [String] = []
    @Previewable @State var other = ""

    let options = [
        ChoiceInput.Option(id: "cat", title: "Cat"),
        ChoiceInput.Option(id: "dog", title: "Dog"),
        ChoiceInput.Option(id: "none", title: "None", isExclusive: true)
    ]

    Form {
        ChoiceInput(options: options, selection: $single, otherText: $other)
        ChoiceInput(options: options, allowsMultiple: true, allowsOther: true, selection: $multiple, otherText: $other)
    }
}
