import SwiftUI
import Askit

struct SectionView: View {

    let section: QuestionnaireSection
    @Binding var session: FormSession

    var body: some View {
        Form {
            if let description = section.description {
                Text(text(description))
                    .foregroundStyle(.secondary)
            }

            ForEach(session.visibleQuestions(in: section)) { question in
                QuestionView(session: $session, question: question)
            }
        }
        .navigationTitle(text(section.title))
    }

    private func text(_ text: LocalizedText) -> String {
        text.text(for: session.language, defaultLanguage: session.questionnaire.defaultLanguage)
    }
}
