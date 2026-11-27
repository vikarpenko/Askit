import SwiftUI

struct RatingInput: View {

    let title: String
    @Binding var value: Int?

    let min: Int
    let max: Int
    var stars = true

    private let columns = [GridItem(.adaptive(minimum: 32), spacing: 4)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 4) {
            ForEach(min...max, id: \.self) { rating in
                Button {
                    value = (value == rating) ? nil : rating
                } label: {
                    Group {
                        if stars {
                            star(rating)
                        } else {
                            number(rating)
                        }
                    }
                    .frame(width: 32, height: 32)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("\(rating)")
                .accessibilityAddTraits(value == rating ? .isSelected : [])
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    private func star(_ rating: Int) -> some View {
        let isFilled = rating <= (value ?? min - 1)
        return Image(systemName: isFilled ? "star.fill" : "star")
            .font(.title2)
            .foregroundStyle(isFilled ? .yellow : .secondary)
    }

    private func number(_ rating: Int) -> some View {
        let isSelected = value == rating
        return Text("\(rating)")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(isSelected ? Color.accentColor : Color.secondary.opacity(0.15), in: .circle)
            .foregroundStyle(isSelected ? .white : .primary)
    }
}

#Preview {
    @Previewable @State var stars: Int?
    @Previewable @State var value: Int?

    Form {
        RatingInput(title: "How likely are you to recommend us?", value: $value, min: 0, max: 10, stars: false)
        RatingInput(title: "Rate the app", value: $stars, min: 1, max: 5)
    }
}
