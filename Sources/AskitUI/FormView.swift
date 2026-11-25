import SwiftUI
import Askit

public struct FormView: View {

    @Binding var session: FormSession
    let onSubmit: (Response) -> Void

    @State private var pageIndex = 0

    public init(session: Binding<FormSession>, onSubmit: @escaping (Response) -> Void) {
        self._session = session
        self.onSubmit = onSubmit
    }

    public var body: some View {
        NavigationStack {
            if let section = currentSection {
                SectionView(section: section, session: $session)
                    .safeAreaInset(edge: .bottom) {
                        footer(section)
                    }
            } else {
                ContentUnavailableView("No Questions", systemImage: "questionmark.circle")
            }
        }
        .onChange(of: session.visibleSections.count) { _, count in
            pageIndex = min(pageIndex, max(count - 1, 0))
        }
    }

    private var currentSection: QuestionnaireSection? {
        let sections = session.visibleSections
        return sections.indices.contains(pageIndex) ? sections[pageIndex] : nil
    }

    private func footer(_ section: QuestionnaireSection) -> some View {
        let sections = session.visibleSections
        let isLast = pageIndex == sections.count - 1

        return HStack {
            Button("Back") {
                pageIndex -= 1
            }
            .disabled(pageIndex == 0)

            Spacer()

            Text("\(pageIndex + 1) / \(sections.count)")
                .foregroundStyle(.secondary)

            Spacer()

            if isLast {
                Button("Submit") {
                    if let response = try? session.makeResponse() {
                        onSubmit(response)
                    }
                }
                .disabled(!session.canSubmit)
            } else {
                Button("Next") {
                    pageIndex += 1
                }
                .disabled(hasIssues(in: section))
            }
        }
        .padding()
        .background(.bar)
    }

    private func hasIssues(in section: QuestionnaireSection) -> Bool {
        session.visibleQuestions(in: section).contains { question in
            session.issues.contains { $0.questionId == question.id }
        }
    }
}
