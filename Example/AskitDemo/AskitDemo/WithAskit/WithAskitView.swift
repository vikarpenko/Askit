import SwiftUI
import Askit
import AskitUI

struct WithAskitView: View {

    @State private var service = AskitService(
        client: LocalServer(),
        directory: .documentsDirectory.appending(path: "Askit")
    )
    @State private var session: FormSession?
    @State private var errorMessage: String?
    @State private var isDraftInvalid = false
    @State private var isSubmitting = false

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if let errorMessage {
                ContentUnavailableView(
                    "Something went wrong",
                    systemImage: "exclamationmark.triangle",
                    description: Text(errorMessage)
                )
            } else if let session = Binding($session) {
                FormView(session: session) { response in
                    Task { await submit(response) }
                }
            } else {
                ProgressView()
            }
        }
        .navigationTitle("With Askit")
        .task { await start() }
        .task(id: session) { await saveDraft() }
        .onChange(of: scenePhase, initial: true) {
            if scenePhase == .active {
                Task { try? await service.sendPending() }
            }
        }
        .alert("The questionnaire was updated", isPresented: $isDraftInvalid) {
            Button("OK") {}
        } message: {
            Text("Please fill in the questionnaire again.")
        }
    }

    private func start() async {
        do {
            let result = try await service.startSession(questionnaireId: "demo")
            session = result.session
            isDraftInvalid = result.isDraftOutdated
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func saveDraft() async {
        guard let session, !isSubmitting else { return }

        try? await Task.sleep(for: .milliseconds(500))
        guard !Task.isCancelled, !isSubmitting else { return }

        try? await service.saveDraft(session)
    }

    private func submit(_ response: Response) async {
        isSubmitting = true

        do {
            try await service.submit(response)
            dismiss()
        } catch {
            isSubmitting = false
            errorMessage = error.localizedDescription
        }
    }
}
