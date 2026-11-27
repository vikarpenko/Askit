import SwiftUI

struct BooleanInput: View {

    let title: String
    @Binding var value: Bool?

    var body: some View {
        Picker(title, selection: $value) {
            Text("Not set").tag(Bool?.none)
            Text("Yes").tag(Bool?.some(true))
            Text("No").tag(Bool?.some(false))
        }
        .pickerStyle(.menu)
        .labelsHidden()
    }
}

#Preview {
    @Previewable @State var value: Bool?

    Form {
        BooleanInput(title: "Do you have a pet?", value: $value)
    }
}
