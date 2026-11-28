import SwiftUI

struct NumberInput: View {

    let title: String
    @Binding var value: Double?

    var isInteger = false

    @State private var text = ""

    var body: some View {
        TextField("Number", text: $text)
            .textFieldStyle(.roundedBorder)
            .accessibilityLabel(title)
            .onChange(of: value, initial: true) {
                if parse(text) != value {
                    text = value?.formatted(.number.grouping(.never)) ?? ""
                }
            }
            .onChange(of: text) {
                let filtered = filter(text)
                if filtered != text {
                    text = filtered
                    return
                }
                value = parse(text)
            }
    }

    private func parse(_ text: String) -> Double? {
        Double(text.replacingOccurrences(of: ",", with: "."))
    }

    private func filter(_ input: String) -> String {
        var result = ""
        var hasSeparator = false

        for char in input {
            if char.isASCII && char.isNumber {
                result.append(char)
            } else if char == "-" && result.isEmpty {
                result.append(char)
            } else if (char == "." || char == ",")
                        && !isInteger && !hasSeparator
                        && result.last?.isNumber == true {
                result.append(char)
                hasSeparator = true
            }
        }
        return result
    }
}

#Preview {
    @Previewable @State var integer: Double?
    @Previewable @State var decimal: Double?

    Form {
        NumberInput(title: "Your age", value: $integer, isInteger: true)
        NumberInput(title: "Your height, m", value: $decimal)
    }
}
