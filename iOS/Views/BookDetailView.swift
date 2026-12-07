import SwiftUI

struct BookDetailView: View {
    let bookID: UUID
    @ObservedObject var viewModel: CatalogViewModel
    @State private var detailsExpanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            if let book = viewModel.state.books.first(where: { $0.id == bookID }) {
                VStack(alignment: .leading, spacing: 20) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 52))
                        .foregroundStyle(Color.accentColor)
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)
                    Text(book.title)
                        .font(.title.bold())
                        .accessibilityIdentifier("detailTitle")
                    Text(book.author).font(.title3).foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Статус читання").font(.headline)
                        Menu {
                            ForEach(ReadingStatus.allCases, id: \.self) { status in
                                Button(status.rawValue) {
                                    viewModel.changeStatus(id: bookID, to: status)
                                }
                            }
                        } label: {
                            Label(book.status.rawValue, systemImage: book.status == .finished ? "checkmark.circle.fill" : "book")
                        }
                        .accessibilityIdentifier("statusMenu")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))

                    VStack(alignment: .leading, spacing: 12) {
                        Button {
                            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
                                detailsExpanded.toggle()
                            }
                        } label: {
                            HStack {
                                Text(detailsExpanded ? "Приховати деталі" : "Показати деталі")
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .rotationEffect(.degrees(detailsExpanded ? 180 : 0))
                            }
                        }
                        .accessibilityIdentifier("toggleDetails")
                        if detailsExpanded {
                            VStack(alignment: .leading, spacing: 6) {
                                Divider()
                                Text("Рік видання: \(book.publicationDescription)")
                                    .accessibilityIdentifier("publicationYear")
                            }
                            .transition(reduceMotion ? .identity : .opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Text("Книгу не знайдено.").padding()
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Деталі книги")
        .navigationBarTitleDisplayMode(.inline)
    }
}
