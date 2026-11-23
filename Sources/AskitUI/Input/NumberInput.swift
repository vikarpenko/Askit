import SwiftUI

struct NumberInput: View {

    @Binding var value: Double?
    var isInteger = false

    @State private var text = ""

    var body: some View {
        TextField("Number", text: $text)
            .onAppear {
                text = value?.formatted(.number.grouping(.never)) ?? ""
            }
            .onChange(of: text) {
                let filtered = filter(text)
                if filtered != text {
                    text = filtered
                    return
                }
                value = Double(text.replacingOccurrences(of: ",", with: "."))
            }
    }

    private func filter(_ input: String) -> String {
        var result = ""
        var hasSeparator = false

        for char in input {
            if char.isNumber {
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
        NumberInput(value: $integer, isInteger: true)
        NumberInput(value: $decimal)
    }
}
