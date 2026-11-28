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
                .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 8, trailing: 4))
                .listRowBackground(Color.clear)
            } header: {
                if let description = session.questionnaire.description {
                    Text(text(description))
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(.primary)
                        .textCase(nil)
                        .listRowInsets(EdgeInsets(top: 0, leading: 2, bottom: 16, trailing: 8))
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
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Color(.secondarySystemGroupedBackground))
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .listSectionSpacing(8)
    }

    private func text(_ text: LocalizedText) -> String {
        text.text(for: session.language, defaultLanguage: session.questionnaire.defaultLanguage)
    }
}
