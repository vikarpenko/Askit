import SwiftUI

/// The Askit demo survey, rebuilt by hand in plain SwiftUI.
///
/// It re-implements what Askit provides out of the box: paging, conditional
/// questions, validation, error messages and styling.
struct WithoutAskitView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var email = ""
    @State private var age = ""
    @State private var birthday: String?
    @State private var hasPet: Bool?
    @State private var pet: [String] = []
    @State private var petOther = ""
    @State private var liked: Bool?
    @State private var rating: Int?
    @State private var favorite: [String] = []
    @State private var comment = ""

    @State private var pageIndex = 0
    @State private var showErrors = false

    private let pageCount = 3
    private let otherId = "other"

    private let petOptions = [
        ChoiceList.Option(id: "cat", title: "Cat"),
        ChoiceList.Option(id: "dog", title: "Dog"),
        ChoiceList.Option(id: "fish", title: "Fish"),
        ChoiceList.Option(id: "Leo", title: "Leo")
    ]

    private let featureOptions = [
        ChoiceList.Option(id: "conditions", title: "Conditional questions"),
        ChoiceList.Option(id: "offline", title: "Offline mode"),
        ChoiceList.Option(id: "drafts", title: "Drafts"),
        ChoiceList.Option(id: "none", title: "None of these", isExclusive: true)
    ]

    var body: some View {
        Form {
            header

            switch pageIndex {
            case 0: aboutYou
            case 1: pets
            default: feedback
            }
        }
        .navigationTitle("Demo")
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .listSectionSpacing(8)
        .safeAreaInset(edge: .bottom) { footer }
        .onChange(of: pageIndex) { showErrors = false }
    }

    private var sectionTitle: String {
        ["About you", "Pets", "Feedback"][pageIndex]
    }

    private var header: some View {
        Section {
            Text(sectionTitle)
                .font(.title2.bold())
                .frame(maxWidth: .infinity, alignment: .leading)
                .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 8, trailing: 4))
                .listRowBackground(Color.clear)
        } header: {
            Text("A short survey that shows what Askit can do.")
                .font(.callout.weight(.semibold))
                .foregroundStyle(.primary)
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 2, bottom: 16, trailing: 8))
        }
    }

    @ViewBuilder
    private var aboutYou: some View {
        card("Your name", required: true, error: nameError) {
            TextField("Answer", text: $name)
                .textFieldStyle(.roundedBorder)
        }

        card("Email", hint: "We will only use it to reply to you.", error: emailError) {
            TextField("Answer", text: $email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }

        card("Your age", error: ageError) {
            TextField("Number", text: $age)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numberPad)
        }

        card("Your birthday", error: nil) {
            DateField(value: $birthday)
        }
    }

    @ViewBuilder
    private var pets: some View {
        card("Do you have a pet?", required: true, error: hasPetError) {
            BoolPicker(value: $hasPet)
        }

        if hasPet == true {
            card("Which pet?", required: true, error: petError) {
                ChoiceList(
                    selection: $pet,
                    otherText: $petOther,
                    options: petOptions,
                    allowsOther: true
                )
            }
        }
    }

    @ViewBuilder
    private var feedback: some View {
        card("Did you like the app?", required: true, error: likedError) {
            BoolPicker(value: $liked)
        }

        card("Rate the app", error: nil) {
            Stars(value: $rating)
        }

        card("Which features did you like?", hint: "Choose up to two.", error: favoriteError) {
            ChoiceList(
                selection: $favorite,
                otherText: .constant(""),
                options: featureOptions,
                allowsMultiple: true
            )
        }

        card("Anything else?", error: commentError) {
            TextField("Answer", text: $comment, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(5)
        }
    }

    @ViewBuilder
    private func card(
        _ title: String,
        required: Bool = false,
        hint: String? = nil,
        error: String?,
        @ViewBuilder content: () -> some View
    ) -> some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text(title + (required ? " *" : ""))
                    .font(.headline)

                if let hint {
                    Text(hint)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                content()

                if showErrors, let error {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.circle")
                        Text(error)
                    }
                    .font(.footnote)
                    .foregroundStyle(.red)
                }
            }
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

    private var footer: some View {
        let isLast = pageIndex == pageCount - 1

        return HStack {
            Button("Back") { pageIndex -= 1 }
                .disabled(pageIndex == 0)

            Spacer()

            Text("\(pageIndex + 1) / \(pageCount)")
                .foregroundStyle(.secondary)

            Spacer()

            if isLast {
                Button("Submit") { submit() }
            } else {
                Button("Next") { next() }
            }
        }
        .padding()
        .background(.bar)
    }

    private func next() {
        if hasErrors(on: pageIndex) {
            showErrors = true
        } else {
            pageIndex += 1
        }
    }

    private func submit() {
        if (0..<pageCount).contains(where: hasErrors(on:)) {
            showErrors = true
        } else {
            dismiss()
        }
    }

    private func hasErrors(on page: Int) -> Bool {
        switch page {
        case 0: nameError != nil || emailError != nil || ageError != nil
        case 1: hasPetError != nil || petError != nil
        default: likedError != nil || favoriteError != nil || commentError != nil
        }
    }

    private var nameError: String? {
        name.trimmingCharacters(in: .whitespaces).isEmpty ? "This question is required." : nil
    }

    private var emailError: String? {
        guard !email.isEmpty else { return nil }
        let pattern = #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#
        return email.range(of: pattern, options: .regularExpression) != nil
            ? nil : "The answer has an invalid format."
    }

    private var ageError: String? {
        guard !age.isEmpty else { return nil }
        guard let value = Int(age), (0...120).contains(value) else {
            return "The number is out of the allowed range."
        }
        return nil
    }

    private var hasPetError: String? {
        hasPet == nil ? "This question is required." : nil
    }

    private var petError: String? {
        guard hasPet == true else { return nil }
        if pet.isEmpty { return "This question is required." }
        if pet.contains(otherId), petOther.trimmingCharacters(in: .whitespaces).isEmpty {
            return "Please specify your answer."
        }
        return nil
    }

    private var likedError: String? {
        liked == nil ? "This question is required." : nil
    }

    private var favoriteError: String? {
        favorite.count > 2 ? "Select a different number of options." : nil
    }

    private var commentError: String? {
        comment.count > 300 ? "The answer is too long." : nil
    }
}

private struct BoolPicker: View {
    @Binding var value: Bool?

    var body: some View {
        Picker("", selection: $value) {
            Text("Not set").tag(Bool?.none)
            Text("Yes").tag(Bool?.some(true))
            Text("No").tag(Bool?.some(false))
        }
        .pickerStyle(.menu)
        .labelsHidden()
    }
}

private struct Stars: View {
    @Binding var value: Int?

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { rating in
                Button {
                    value = (value == rating) ? nil : rating
                } label: {
                    Image(systemName: rating <= (value ?? 0) ? "star.fill" : "star")
                        .font(.title2)
                        .foregroundStyle(rating <= (value ?? 0) ? .yellow : .secondary)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.borderless)
            }
        }
    }
}

private struct DateField: View {
    @Binding var value: String?

    @State private var date = Date()
    private let format = Date.ISO8601FormatStyle(timeZone: .current).year().month().day()

    var body: some View {
        HStack {
            if value != nil {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()

                Spacer()

                Button("Clear") { value = nil }
                    .buttonStyle(.borderless)
            } else {
                Button("Choose date") { value = date.formatted(format) }
                    .buttonStyle(.borderless)
            }
        }
        .onChange(of: value, initial: true) {
            if let value, let parsed = try? Date(value, strategy: format) {
                date = parsed
            }
        }
        .onChange(of: date) {
            if value != nil { value = date.formatted(format) }
        }
    }
}

private struct ChoiceList: View {

    struct Option: Identifiable {
        let id: String
        let title: String
        var isExclusive = false
    }

    @Binding var selection: [String]
    @Binding var otherText: String

    let options: [Option]
    var allowsMultiple = false
    var allowsOther = false

    private let otherId = "other"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(allOptions) { option in
                Button {
                    toggle(option)
                } label: {
                    Label(option.title, systemImage: icon(for: option))
                        .foregroundStyle(.primary)
                }
                .buttonStyle(.borderless)
            }

            if selection.contains(otherId) {
                TextField("Please specify", text: $otherText)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private var allOptions: [Option] {
        allowsOther ? options + [Option(id: otherId, title: "Other")] : options
    }

    private func icon(for option: Option) -> String {
        let isSelected = selection.contains(option.id)
        if allowsMultiple {
            return isSelected ? "checkmark.square.fill" : "square"
        }
        return isSelected ? "largecircle.fill.circle" : "circle"
    }

    private func toggle(_ option: Option) {
        if selection.contains(option.id) {
            selection.removeAll { $0 == option.id }
            return
        }

        if !allowsMultiple || option.isExclusive {
            selection = [option.id]
            return
        }

        selection.removeAll { id in
            options.contains { $0.id == id && $0.isExclusive }
        }
        selection.append(option.id)
    }
}
