import SwiftUI

struct TextInput: View {

    @Binding var text: String
    var multiline = false

    var body: some View {
        TextField("Answer", text: $text, axis: multiline ? .vertical : .horizontal)
            .lineLimit(multiline ? 5 : 1)
    }
}

#Preview {
    @Previewable @State var short = ""
    @Previewable @State var long = ""

    Form {
        TextInput(text: $short)
        TextInput(text: $long, multiline: true)
    }
}
