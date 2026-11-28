import SwiftUI

struct TextInput: View {

    let title: String
    @Binding var text: String

    var multiline = false

    var body: some View {
        TextField("Answer", text: $text, axis: multiline ? .vertical : .horizontal)
            .lineLimit(multiline ? 5 : 1)
            .textFieldStyle(.roundedBorder)
            .accessibilityLabel(title)
    }
}

#Preview {
    @Previewable @State var short = ""
    @Previewable @State var long = ""

    Form {
        TextInput(title: "What is your name?", text: $short)
        TextInput(title: "Tell us about yourself", text: $long, multiline: true)
    }
}
