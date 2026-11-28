import SwiftUI
import Askit

struct SectionView: View {

    let section: QuestionnaireSection
    @Binding var session: FormSession

    var showsIssues = false

    var body: some View {
        let issues = showsIssues ? session.issues : []

        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(text(section.title))
                        .font(.title2.bold())

                    if let description = section.description {
                        Text(text(description))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } header: {
                if let description = session.questionnaire.description {
                    Text(text(description))
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(.primary)
                        .textCase(nil)
                        .padding(.bottom, 16)
                }
            }

            ForEach(session.visibleQuestions(in: section)) { question in
                Section {
                    QuestionView(
                        question: question,
                        session: $session,
                        issues: issues.filter { $0.questionId == question.id }.map(\.kind)
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private func text(_ text: LocalizedText) -> String {
        text.text(for: session.language, defaultLanguage: session.questionnaire.defaultLanguage)
    }
}
