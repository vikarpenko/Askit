import SwiftUI
import Askit

struct QuestionView: View {

    @Binding var session: FormSession
    let question: Question

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text(question.text) + (question.isRequired ? " *" : ""))
                .font(.headline)

            input
        }
    }

    @ViewBuilder
    private var input: some View {
        switch question.type {
        case .text(let multiline):
            TextInput(
                text: Binding(
                    get: { stringBinding.wrappedValue ?? "" },
                    set: { stringBinding.wrappedValue = $0.isEmpty ? nil : $0 }
                ),
                multiline: multiline
            )

        case .integer:
            NumberInput(value: numberBinding, isInteger: true)

        case .decimal:
            NumberInput(value: numberBinding)

        case .boolean:
            BooleanInput(value: boolBinding)

        case let .rating(min, max):
            RatingInput(value: ratingBinding, min: min, max: max)

        case .date:
            DateInput(value: stringBinding)

        case .singleChoice(let options):
            choiceInput(options, multiple: false)

        case .multipleChoice(let options):
            choiceInput(options, multiple: true)

        default:
            Text("Not supported yet")
                .foregroundStyle(.secondary)
        }
    }

    private func choiceInput(_ options: ChoiceOptions, multiple: Bool) -> some View {
        ChoiceInput(
            options: session.questionnaire.choices(for: question).map {
                .init(id: $0.id, title: text($0.text), isExclusive: $0.isExclusive)
            },
            allowsMultiple: multiple,
            allowsOther: options.allowOther,
            selection: selectionBinding(multiple: multiple),
            otherText: otherTextBinding
        )
    }

    private var stringBinding: Binding<String?> {
        Binding(
            get: {
                if case .string(let value) = session.answers[question.id] {
                    return value
                }
                return nil
            },
            set: { save($0.map(AnswerValue.string)) }
        )
    }

    private var numberBinding: Binding<Double?> {
        Binding(
            get: {
                if case .number(let value) = session.answers[question.id] {
                    return value
                }
                return nil
            },
            set: { save($0.map(AnswerValue.number)) }
        )
    }

    private var boolBinding: Binding<Bool?> {
        Binding(
            get: {
                if case .bool(let value) = session.answers[question.id] {
                    return value
                }
                return nil
            },
            set: { save($0.map(AnswerValue.bool)) }
        )
    }

    private var ratingBinding: Binding<Int?> {
        Binding(
            get: {
                if case .number(let value) = session.answers[question.id] {
                    return Int(value)
                }
                return nil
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
