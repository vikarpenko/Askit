import SwiftUI
import Askit

/// A SwiftUI form for filling in a questionnaire.
///
/// Displays one section per page, handles conditional visibility, and validates answers.
/// Embed in a `NavigationStack` to display the questionnaire title.
///
/// ```swift
/// NavigationStack {
///     FormView(session: $session) { response in
///         Task { try await service.submit(response) }
///     }
/// }
/// ```
public struct FormView: View {

    @Binding var session: FormSession
    let onSubmit: (Response) -> Void

    @State private var pageIndex = 0
    @State private var showsIssues = false
    @State private var isSubmitted = false

    /// Creates a form for the given session.
    ///
    /// - Parameters:
    ///   - session: The session that stores the user's answers.
    ///   - onSubmit: Called once with the response when the user submits a valid form.
    public init(session: Binding<FormSession>, onSubmit: @escaping (Response) -> Void) {
        self._session = session
        self.onSubmit = onSubmit
    }

    public var body: some View {
        Group {
            if let section = currentSection {
                SectionView(
                    section: section,
                    session: $session,
                    showsIssues: showsIssues
                )
                .safeAreaInset(edge: .bottom) {
                    footer(section)
                }
            } else {
                ContentUnavailableView("No Questions", systemImage: "questionmark.circle")
            }
        }
        .navigationTitle(session.questionnaire.title.text(
            for: session.language,
            defaultLanguage: session.questionnaire.defaultLanguage
        ))
        .onChange(of: session.visibleSections.count) { _, count in
            pageIndex = min(pageIndex, max(count - 1, 0))
        }
        .onChange(of: pageIndex) {
            showsIssues = false
        }
    }

    private var currentSection: QuestionnaireSection? {
        let sections = session.visibleSections
        return sections.indices.contains(pageIndex) ? sections[pageIndex] : nil
    }

    private func footer(_ section: QuestionnaireSection) -> some View {
        let pageCount = session.visibleSections.count
        let isLast = pageIndex == pageCount - 1

        return HStack {
            Button("Back") {
                pageIndex -= 1
            }
            .disabled(pageIndex == 0)

            Spacer()

            Text("\(pageIndex + 1) / \(pageCount)")
                .foregroundStyle(.secondary)
                .accessibilityLabel("Page \(pageIndex + 1) of \(pageCount)")

            Spacer()

            if isLast {
                Button("Submit") {
                    submit()
                }
            } else {
                Button("Next") {
                    if hasIssues(in: section) {
                        showsIssues = true
                    } else {
                        pageIndex += 1
                    }
                }
            }
        }
        .disabled(isSubmitted)
        .padding()
        .background(.bar)
    }

    private func submit() {
        guard !isSubmitted else { return }

        do {
            let response = try session.makeResponse()
            isSubmitted = true
            onSubmit(response)
        } catch {
            showsIssues = true
        }
    }

    private func hasIssues(in section: QuestionnaireSection) -> Bool {
        let questionIds = Set(session.issues.map(\.questionId))
        return session.visibleQuestions(in: section).contains { questionIds.contains($0.id) }
    }
}
