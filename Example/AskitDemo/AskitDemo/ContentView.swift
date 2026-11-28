import SwiftUI

struct ContentView: View {

    enum Mode: Hashable {
        case withoutAskit
        case withAskit
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Take the questionnaires") {
                    NavigationLink(value: Mode.withoutAskit) {
                        Label("Without Askit", systemImage: "pencil.line")
                    }

                    NavigationLink(value: Mode.withAskit) {
                        Label("With Askit", systemImage: "sparkles")
                    }
                }
            }
            .navigationTitle("Askit Demo")
            .navigationDestination(for: Mode.self) { mode in
                switch mode {
                case .withoutAskit:
                    WithoutAskitView()
                case .withAskit:
                    WithAskitView()
                }
            }
        }
    }
}
