import SwiftUI
import Askit

struct QuestionView: View {

    let question: Question
    @Binding var session: FormSession

    var issues: [AnswerIssue.Kind] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text(question.text) + (question.isRequired ? " *" : ""))
                .font(.headline)
                .accessibilityLabel(text(question.text) + (question.isRequired ? ", required" : ""))
                .accessibilityAddTraits(.isHeader)

            if let hint = question.hint {
                Text(text(hint))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            input

            ForEach(issues, id: \.self) { issue in
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle")
                    Text(issue.message)
                }
                .font(.footnote)
                .foregroundStyle(.red)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Error: \(issue.message)")
            }
        }
    }

    private var title: String {
        text(question.text)
    }

    @ViewBuilder
    private var input: some View {
        switch question.type {
        case .text(let multiline):
            TextInput(
                title: title,
                text: Binding(
                    get: { stringBinding.wrappedValue ?? "" },
                    set: { stringBinding.wrappedValue = $0.isEmpty ? nil : $0 }
                ),
                multiline: multiline
            )

        case .integer:
            NumberInput(title: title, value: numberBinding, isInteger: true)

        case .decimal:
            NumberInput(title: title, value: numberBinding)

        case .boolean:
            BooleanInput(title: title, value: boolBinding)

        case let .rating(min, max):
            RatingInput(title: title, value: ratingBinding, min: min, max: max, stars: min == 1 && max <= 5)

        case .date:
            DateInput(title: title, value: stringBinding)

        case .singleChoice(let options):
            choiceInput(options, multiple: false)

        case .multipleChoice(let options):
            choiceInput(options, multiple: true)
        }
    }

    private func choiceInput(_ options: ChoiceOptions, multiple: Bool) -> some View {
        ChoiceInput(
            title: title,
            selection: selectionBinding(multiple: multiple),
            otherText: otherTextBinding,
            options: session.questionnaire.choices(for: question).map {
                .init(id: $0.id, title: text($0.text), isExclusive: $0.isExclusive)
            },
            allowsMultiple: multiple,
            allowsOther: options.allowOther
        )
    }

    private var stringBinding: Binding<String?> {
        Binding(
            get: {
                switch session.answers[question.id] {
                case .string(let value): value
                default: nil
                }
            },
            set: { save($0.map(AnswerValue.string)) }
        )
    }

    private var numberBinding: Binding<Double?> {
        Binding(
            get: {
                switch session.answers[question.id] {
                case .number(let value): value
                default: nil
                }
            },
            set: { save($0.map(AnswerValue.number)) }
        )
    }

    private var boolBinding: Binding<Bool?> {
        Binding(
            get: {
                switch session.answers[question.id] {
                case .bool(let value): value
                default: nil
                }
            },
            set: { save($0.map(AnswerValue.bool)) }
        )
    }

    private var ratingBinding: Binding<Int?> {
        Binding(
            get: {
                switch session.answers[question.id] {
                case .number(let value): Int(value)
                default: nil
                }
            },
            set: { save($0.map { .number(Double($0)) }) }
        )
    }

    private func selectionBinding(multiple: Bool) -> Binding<[String]> {
        Binding(
            get: {
                switch session.answers[question.id] {
                case .string(let id): [id]
                case .list(let ids): ids
                default: []
                }
            },
            set: { ids in
                save(ids.isEmpty ? nil : multiple ? .list(ids) : .string(ids[0]))
            }
        )
    }

    private var otherTextBinding: Binding<String> {
        Binding(
            get: { session.otherTexts[question.id] ?? "" },
            set: { _ = session.setOtherText($0, for: question.id) }
        )
    }

    private func save(_ value: AnswerValue?) {
        if let value {
            _ = session.setAnswer(value, for: question.id)
        } else {
            session.clearAnswer(for: question.id)
        }
    }

    private func text(_ value: LocalizedText) -> String {
        value.text(
            for: session.language,
            defaultLanguage: session.questionnaire.defaultLanguage
        )
    }
}
