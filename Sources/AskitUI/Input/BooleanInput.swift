import SwiftUI

struct BooleanInput: View {

    @Binding var value: Bool?

    var body: some View {
        Picker("Answer", selection: $value) {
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
        BooleanInput(value: $value)
    }
}
